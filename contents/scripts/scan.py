#!/usr/bin/env python3
"""
Calls all other "scan_*.py" scripts in this folder and collates their output into one JSON array.

No external dependencies -- stdlib only, Python 3.6+ compatible.
"""

import os
import sys
import subprocess
import json

def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))

    scan_files = [
        f for f in os.listdir(script_dir)
        if f.startswith('scan_') and f.endswith('.py')
    ]

    collated_results = []

    for filename in scan_files:
        filepath = os.path.join(script_dir, filename)

        try:
            result = subprocess.run(
                [sys.executable, filepath],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,  # Equivalent to universal_newlines=True
                check=False # Don't raise an error if the script exits with non-zero
            )

            if result.stdout.strip():
                try:
                    data = json.loads(result.stdout)

                    if isinstance(data, list):
                        collated_results.extend(data)

                except json.JSONDecodeError:
                    pass

        except Exception:
            pass

    valid_entries = [entry for entry in collated_results if isinstance(entry, dict) and "name" in entry]
    seen_names = set()
    unique_entries = []
    for entry in valid_entries:
        name = entry["name"]
        if name not in seen_names:
            seen_names.add(name)
            unique_entries.append(entry)
    collated_results = unique_entries

    print(json.dumps(collated_results, indent=2))

if __name__ == "__main__":
    main()
