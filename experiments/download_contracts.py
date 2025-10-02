#!/usr/bin/env python3
"""
Download Solidity Contracts from Hugging Face DISL

This script downloads unique Solidity contracts (version 0.6+) from the 
Hugging Face DISL dataset to build a comprehensive evaluation dataset.

Usage:
    python download_contracts.py
    
Output:
    - Downloads contracts to dataset/ directory
    - Skips duplicates based on content hash
    - Target: 1000 unique contracts
"""

from datasets import load_dataset
import os
from pathlib import Path
import re
from typing import List, Tuple, Optional

def is_solidity_06_plus(source_code: str) -> bool:
    """
    Check if the source code uses Solidity 0.6 or higher.
    Optimized for speed.
    """
    # Quick check for common 0.6+ patterns first
    if any(version in source_code for version in ['0.6', '0.7', '0.8', '0.9']):
        # Look for pragma solidity statements
        pragma_pattern = r'pragma\s+solidity\s+([^;]+);'
        matches = re.findall(pragma_pattern, source_code, re.IGNORECASE)
        
        if not matches:
            return False
        
        for match in matches:
            version_str = match.strip()
            
            # Handle version ranges like ^0.6.0, >=0.6.0, etc.
            if '^' in version_str:
                version = version_str.split('^')[1].strip()
            elif '>=' in version_str:
                version = version_str.split('>=')[1].strip()
            elif '>' in version_str:
                version = version_str.split('>')[1].strip()
            else:
                version = version_str
            
            # Quick version check
            try:
                if version.startswith('0.') and len(version.split('.')) >= 2:
                    parts = version.split('.')
                    major = int(parts[0])
                    minor = int(parts[1])
                    if major == 0 and minor >= 6:
                        return True
                elif any(version.startswith(v) for v in ['0.6', '0.7', '0.8', '0.9']):
                    return True
            except (ValueError, IndexError):
                continue
    
    return False

def create_single_solidity_file(sample, index, output_dir="dataset"):
    """
    Create a single Solidity file from a dataset sample immediately.
    """
    output_path = Path(output_dir)
    output_path.mkdir(exist_ok=True)
    
    source_code = sample.get('source_code', '')
    filename = f"sample_{index:03d}.sol"
    file_path = output_path / filename
    
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(source_code)
    
    return file_path, len(source_code)

def create_solidity_files_from_samples(samples, output_dir="dataset"):
    """
    Create individual Solidity files from dataset samples.
    
    Args:
        samples: List of dataset samples
        output_dir: Directory to save the files (default: "dataset")
    """
    # Create output directory
    output_path = Path(output_dir)
    output_path.mkdir(exist_ok=True)
    
    print(f"Creating Solidity files in: {output_path.absolute()}")
    
    for i, sample in enumerate(samples):
        # Get source code
        source_code = sample.get('source_code', '')
        
        # Create filename
        filename = f"sample_{i:03d}.sol"
        file_path = output_path / filename
        
        # Write the file
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(source_code)
        
        print(f"Created: {filename} ({len(source_code)} characters)")
    
    print(f"\nCreated {len(samples)} Solidity files in {output_path.absolute()}")

# Configuration
TARGET_COUNT = 1000  # Target 1000 total contracts
BATCH_SIZE = 100  # Larger batches for better efficiency
MAX_POSITION = 50000  # Increased search space for 1000 contracts
PROGRESS_INTERVAL = 500  # Show progress every N positions

print(f"🚀 Fast Solidity 0.6+ Contract Finder (Optimized)")
print(f"📊 Target: {TARGET_COUNT} files | Batch size: {BATCH_SIZE} | Max search: {MAX_POSITION}")

# Load dataset
dataset = load_dataset("ASSERT-KTH/DISL", "raw", split="train", streaming=True)

# Create output directory
output_dir = Path("dataset")
output_dir.mkdir(exist_ok=True)
print(f"📁 Output directory: {output_dir.absolute()}")

# Load existing contracts to avoid duplicates
print(f"\n🔍 Checking for existing contracts in dataset/...")
existing_contracts = set()
existing_count = 0
for sol_file in output_dir.rglob("*.sol"):
    try:
        content = sol_file.read_text(encoding='utf-8')
        existing_contracts.add(hash(content.strip()))
        existing_count += 1
    except:
        pass

print(f"✅ Found {existing_count} existing contracts (will skip duplicates)")

# Tracking variables
found_samples = []
seen_hashes = existing_contracts.copy()  # Start with existing hashes
files_created = existing_count  # Start counting from existing count
position = 0

print(f"\n🔍 Starting optimized sequential search...")

try:
    # Adjust target to account for existing files
    remaining_target = TARGET_COUNT - existing_count
    print(f"🎯 Need to download {remaining_target} more contracts to reach {TARGET_COUNT} total")
    
    while len(found_samples) < remaining_target and position < MAX_POSITION:
        # Process in batches but sequentially to avoid timeout issues
        try:
            # Take a batch of samples
            batch_iter = dataset.skip(position).take(BATCH_SIZE)
            batch = list(batch_iter)
            
            if not batch:  # End of dataset
                print(f"⚠️  Reached end of dataset at position {position}")
                break
            
            # Process each sample in the batch
            for i, sample in enumerate(batch):
                current_pos = position + i
                source_code = sample.get('source_code', '')
                
                # Quick hash check for duplicates
                code_hash = hash(source_code.strip())
                if code_hash in seen_hashes:
                    continue
                
                # Check if it's Solidity 0.6+
                if is_solidity_06_plus(source_code):
                    # Create file immediately
                    file_path, file_size = create_single_solidity_file(
                        sample, files_created, "dataset"
                    )
                    
                    found_samples.append(sample)
                    seen_hashes.add(code_hash)
                    files_created += 1
                    
                    print(f"✅ Created {files_created}/{TARGET_COUNT}: sample_{files_created-1:03d}.sol ({file_size} chars) [pos {current_pos}]")
                    
                    # Check if we've reached our target
                    if len(found_samples) >= remaining_target:
                        break
            
            position += len(batch)
            
            # Show progress periodically
            if position % PROGRESS_INTERVAL == 0:
                print(f"🔄 Processed {position} contracts, found {len(found_samples)} files ({(len(found_samples)/position)*100:.2f}% success rate)")
                
        except Exception as e:
            print(f"❌ Error processing batch at position {position}: {e}")
            position += BATCH_SIZE  # Skip this batch and continue
            continue
    
except KeyboardInterrupt:
    print(f"\n⏹️  Search interrupted by user")
except Exception as e:
    print(f"❌ Unexpected error: {e}")

# Final results
print(f"\n🎉 Search completed!")
print(f"📊 Final Summary:")
print(f"   - Files created: {files_created}")
print(f"   - Target reached: {'✅ YES' if files_created >= TARGET_COUNT else '❌ NO'}")
print(f"   - Positions searched: {position}")
print(f"   - Success rate: {(files_created/max(position, 1))*100:.3f}%")
print(f"📁 Files saved in: {output_dir.absolute()}")

# Show sample of what was found
if found_samples:
    print(f"\n📝 Sample preview (first file):")
    first_lines = found_samples[0]['source_code'].split('\n')[:8]
    for i, line in enumerate(first_lines):
        print(f"   {i+1}: {line}")
    if len(first_lines) == 8:
        print("   ...")
        
    # List created files
    if files_created <= 10:
        print(f"\n📋 Created files:")
        for i in range(files_created):
            print(f"   - sample_{i:03d}.sol")
    else:
        print(f"\n📋 Created {files_created} files: sample_000.sol to sample_{files_created-1:03d}.sol")
else:
    print("❌ No Solidity 0.6+ files found.")
