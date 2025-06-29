#!/usr/bin/env python3
"""
CodeBLEU Results Visualization Demo

This script demonstrates the complete workflow:
1. Run validations
2. Save results with timestamps
3. Generate HTML reports
4. Start web dashboard
"""

import os
import sys
import time
import subprocess
import webbrowser
from pathlib import Path
from datetime import datetime
from tree_sitter import Parser

def print_step(step_num, title, description=""):
    """Print a formatted step header."""
    print(f"\n{'='*60}")
    print(f"STEP {step_num}: {title}")
    print(f"{'='*60}")
    if description:
        print(description)
    print()

def run_command(cmd, description):
    """Run a command and handle errors."""
    print(f"🔄 {description}...")
    try:
        result = subprocess.run(cmd, shell=True, check=True, capture_output=True, text=True)
        print(f"✅ {description} completed successfully")
        return result.stdout
    except subprocess.CalledProcessError as e:
        print(f"❌ {description} failed: {e}")
        print(f"Error output: {e.stderr}")
        return None

def check_file_exists(file_path, description):
    """Check if a file exists and print status."""
    if Path(file_path).exists():
        print(f"✅ {description}: {file_path}")
        return True
    else:
        print(f"❌ {description} not found: {file_path}")
        return False

def main():
    # import pdb; pdb.set_trace()
    """Main demo function."""
    print("🚀 CodeBLEU Results Visualization Demo")
    print("This demo will show you the complete workflow from validation to dashboard viewing.")
    
    # Step 1: Run Basic Contract Validation
    print_step(1, "Run Basic Contract Validation", 
              "We'll run the basic contract validator to generate some results.")
    
    output = run_command("cd test && python basic_contract_validator.py", "Running basic contract validation")
    print(output)
    if not output:
        print("❌ Demo failed at step 1. Please check the validation setup.")
        return
    
    # Step 2: Check Generated Files
    print_step(2, "Check Generated Files", 
              "Let's verify that the validation created the expected files.")
    
    files_to_check = [
        ("results/basic_contract_*.json", "Validation result file"),
    ]
    
    all_files_exist = True
    for pattern, description in files_to_check:
        files = list(Path(".").glob(pattern))
        if files:
            latest_file = max(files, key=lambda f: f.stat().st_mtime)
            print(f"✅ {description}: {latest_file}")
        else:
            print(f"❌ {description} not found")
            all_files_exist = False
    
    if not all_files_exist:
        print("❌ Some expected files were not generated. Demo cannot continue.")
        return
    
    # Step 3: Generate summary report
    print("\n" + "="*50)
    print("STEP 3: VIEWING RESULTS")
    print("="*50)
    
    print("Results have been saved to the 'results' directory.")
    print("You can view them using the web server:")
    print("1. Start web server: python web_server.py")
    print("2. Open browser to: http://localhost:8000/reports/dashboard.html")
    print("3. Or view individual JSON files in the 'results' directory")
    
    # Step 4: Start Web Server
    print_step(4, "Start Web Dashboard", 
               "We'll start the web server to serve the interactive dashboard.")
    
    # Start web server
    output = run_command("python web_server.py", "Starting web server")
    
    if output:
        print("✅ Web server started successfully!")
        print("🌐 Dashboard available at: http://localhost:8000/reports/dashboard.html")
        print("📊 Results API available at: http://localhost:8000/api/results")
    else:
        print("❌ Failed to start web server")
        return

def show_manual_steps():
    """Show manual steps if demo fails."""
    print("\n📋 Manual Steps to Run the System:")
    print("1. Run validation: cd test && python basic_contract_validator.py")
    print("2. Start dashboard: python web_server.py")
    print("3. Open browser: http://localhost:8000/reports/dashboard.html")

if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print(f"❌ Demo failed with error: {e}")
        show_manual_steps()

parser = Parser()
print(hasattr(parser, "set_language"))  # Should print True 