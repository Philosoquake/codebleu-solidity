#!/usr/bin/env python3
"""
Simple Web Server for CodeBLEU Dashboard

This script serves the HTML dashboard and results files for easy viewing.
"""

import os
import sys
import json
from pathlib import Path
from http.server import HTTPServer, SimpleHTTPRequestHandler
import threading
import time
from datetime import datetime
import webbrowser

class CodeBLEURequestHandler(SimpleHTTPRequestHandler):
    """Custom request handler for serving CodeBLEU dashboard."""
    
    def __init__(self, *args, **kwargs):
        # Set the directory to serve from
        os.chdir(Path(__file__).parent)
        super().__init__(*args, **kwargs)
    
    def end_headers(self):
        # Add CORS headers for development
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        super().end_headers()
    
    def do_GET(self):
        # Handle API requests for results
        if self.path.startswith('/api/results'):
            self.handle_api_results()
            return
        
        # Handle directory listing for results
        if self.path.startswith('/results/'):
            self.handle_results_listing()
            return
        
        # Serve static files normally
        super().do_GET()
    
    def handle_api_results(self):
        """Handle API requests for results data."""
        try:
            results_dir = Path("results")
            if not results_dir.exists():
                self.send_json_response([])
                return
            
            results = []
            for file_path in results_dir.glob("*.json"):
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        result = json.load(f)
                        results.append(result)
                except Exception as e:
                    print(f"Error loading {file_path}: {e}")
            
            # Sort by timestamp (newest first)
            results.sort(key=lambda x: x.get("metadata", {}).get("timestamp", ""), reverse=True)
            
            self.send_json_response(results)
            
        except Exception as e:
            self.send_error_response(f"Error loading results: {e}")
    
    def handle_results_listing(self):
        """Handle directory listing for results."""
        try:
            results_dir = Path("results")
            if not results_dir.exists():
                self.send_json_response([])
                return
            
            files = []
            for file_path in results_dir.glob("*.json"):
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        result = json.load(f)
                        files.append({
                            "filename": file_path.name,
                            "metadata": result.get("metadata", {}),
                            "size": file_path.stat().st_size
                        })
                except Exception as e:
                    print(f"Error reading {file_path}: {e}")
            
            # Sort by timestamp (newest first)
            files.sort(key=lambda x: x.get("metadata", {}).get("timestamp", ""), reverse=True)
            
            self.send_json_response(files)
            
        except Exception as e:
            self.send_error_response(f"Error listing results: {e}")
    
    def send_json_response(self, data):
        """Send JSON response."""
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps(data, indent=2).encode('utf-8'))
    
    def send_error_response(self, message):
        """Send error response."""
        self.send_response(500)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps({"error": message}).encode('utf-8'))

class CodeBLEUWebServer:
    """Web server for serving the CodeBLEU dashboard."""
    
    def __init__(self, host='localhost', port=8000):
        self.host = host
        self.port = port
        self.server = None
        self.server_thread = None
    
    def start(self):
        """Start the web server."""
        try:
            # Create server
            self.server = HTTPServer((self.host, self.port), CodeBLEURequestHandler)
            
            print(f"🚀 Starting CodeBLEU Web Server...")
            print(f"📍 Server running at: http://{self.host}:{self.port}")
            print(f"📊 Dashboard: http://{self.host}:{self.port}/reports/dashboard.html")
            print(f"📁 Results API: http://{self.host}:{self.port}/api/results")
            print(f"⏹️  Press Ctrl+C to stop the server")
            print("-" * 60)
            
            # Start server in a separate thread
            self.server_thread = threading.Thread(target=self.server.serve_forever)
            self.server_thread.daemon = True
            self.server_thread.start()
            
            # Open browser automatically
            self.open_browser()
            
            # Keep main thread alive
            try:
                while True:
                    time.sleep(1)
            except KeyboardInterrupt:
                self.stop()
                
        except Exception as e:
            print(f"❌ Error starting server: {e}")
            sys.exit(1)
    
    def stop(self):
        """Stop the web server."""
        if self.server:
            print("\n🛑 Stopping server...")
            self.server.shutdown()
            self.server.server_close()
            print("✅ Server stopped")
    
    def open_browser(self):
        """Open the dashboard in the default browser."""
        try:
            dashboard_url = f"http://{self.host}:{self.port}/reports/dashboard.html"
            print(f"🌐 Opening dashboard in browser: {dashboard_url}")
            webbrowser.open(dashboard_url)
        except Exception as e:
            print(f"⚠️  Could not open browser automatically: {e}")
            print(f"   Please open manually: http://{self.host}:{self.port}/reports/dashboard.html")

def main():
    """Main function."""
    import argparse
    
    parser = argparse.ArgumentParser(description="CodeBLEU Web Server")
    parser.add_argument("--host", default="localhost", help="Host to bind to (default: localhost)")
    parser.add_argument("--port", type=int, default=8000, help="Port to bind to (default: 8000)")
    
    args = parser.parse_args()
    
    # Start server
    server = CodeBLEUWebServer(args.host, args.port)
    server.start()

if __name__ == "__main__":
    main() 