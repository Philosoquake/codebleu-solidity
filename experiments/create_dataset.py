from datasets import load_dataset
import os
from pathlib import Path
import re

def is_solidity_06_plus(source_code):
    """
    Check if the source code uses Solidity 0.6 or higher.
    
    Args:
        source_code: The source code string
        
    Returns:
        bool: True if Solidity 0.6+, False otherwise
    """
    # Look for pragma solidity statements
    pragma_pattern = r'pragma\s+solidity\s+([^;]+);'
    matches = re.findall(pragma_pattern, source_code, re.IGNORECASE)
    
    if not matches:
        print("  No pragma solidity found")
        return False  # No pragma found, exclude
    
    for match in matches:
        version_str = match.strip()
        print(f"  Found pragma: pragma solidity {version_str};")
        
        # Handle version ranges like ^0.6.0, >=0.6.0, etc.
        if '^' in version_str:
            # Extract the version after ^
            version = version_str.split('^')[1].strip()
            print(f"  Parsed version (from ^): {version}")
        elif '>=' in version_str:
            # Extract the version after >=
            version = version_str.split('>=')[1].strip()
            print(f"  Parsed version (from >=): {version}")
        elif '>' in version_str:
            # Extract the version after >
            version = version_str.split('>')[1].strip()
            print(f"  Parsed version (from >): {version}")
        else:
            # Direct version specification
            version = version_str
            print(f"  Parsed version (direct): {version}")
        
        # Parse version numbers
        try:
            # Handle version formats like 0.6.0, 0.8.19, etc.
            if version.startswith('0.'):
                parts = version.split('.')
                if len(parts) >= 2:
                    major = int(parts[0])
                    minor = int(parts[1])
                    print(f"  Version parts: major={major}, minor={minor}")
                    if major == 0 and minor >= 6:
                        print(f"  ✓ SOLIDITY 0.6+ DETECTED: {version}")
                        return True
                    else:
                        print(f"  ✗ Version too old: {version}")
            elif version.startswith('0.6') or version.startswith('0.7') or version.startswith('0.8') or version.startswith('0.9'):
                print(f"  ✓ SOLIDITY 0.6+ DETECTED: {version}")
                return True
            else:
                print(f"  ✗ Unknown version format: {version}")
        except (ValueError, IndexError) as e:
            print(f"  ✗ Error parsing version '{version}': {e}")
            continue
    
    return False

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

# Load only a tiny portion using streaming to avoid downloading the full dataset
dataset = load_dataset("ASSERT-KTH/DISL", "raw", split="train", streaming=True)

# Set to store unique source codes to avoid duplicates
seen_source_codes = set()
small_dataset = []
target_count = 10
current_position = 0

print(f"Searching for {target_count} distinct Solidity 0.6+ files...")

while len(small_dataset) < target_count and current_position < 1000:  # Safety limit
    # Skip to the current position
    iterator = dataset.skip(current_position).take(1)
    sample = list(iterator)[0]
    source_code = sample.get('source_code', '')
    
    print(f"\n--- Position {current_position} ---")
    # Show first few lines to see the pragma
    lines = source_code.split('\n')
    print("First 5 lines:")
    for i, line in enumerate(lines[:5]):
        print(f"  {i+1}: {line}")
    
    # Check if it's Solidity 0.6+ and not a duplicate
    if is_solidity_06_plus(source_code) and source_code not in seen_source_codes:
        small_dataset.append(sample)
        seen_source_codes.add(source_code)
        print(f"Position {current_position}: Solidity 0.6+ ✓ (Unique - {len(small_dataset)}/{target_count})")
    else:
        if not is_solidity_06_plus(source_code):
            print(f"Position {current_position}: Not Solidity 0.6+ ✗")
        else:
            print(f"Position {current_position}: Duplicate ✗")
    
    current_position += 1

print(f"\nFound {len(small_dataset)} distinct Solidity 0.6+ samples")
print(f"Number of columns: {len(small_dataset[0].keys()) if small_dataset else 0}")

# Create Solidity files from the samples
if small_dataset:
    create_solidity_files_from_samples(small_dataset)
    
    # Show the first sample (always the same)
    first_sample = small_dataset[0]
    print(f"\nFirst sample source code:\n{first_sample['source_code']}")
    
    # Show the second sample (always the same)
    if len(small_dataset) > 1:
        second_sample = small_dataset[1]
        print(f"\nSecond sample source code:\n{second_sample['source_code']}")
else:
    print("No Solidity 0.6+ files found.")
