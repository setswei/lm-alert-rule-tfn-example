#!/usr/bin/env python3
"""
Check LogicMonitor alert rule priorities for duplicates in Terraform files.
"""

import re
import sys
from collections import defaultdict

def check_alert_rule_priorities(file_path):
    """Check for duplicate priorities in logicmonitor_alert_rule resources."""
    
    try:
        with open(file_path, 'r') as f:
            content = f.read()
    except FileNotFoundError:
        print(f"Error: File {file_path} not found")
        return False
    
    # Find all logicmonitor_alert_rule resources
    rule_pattern = r'resource\s+"logicmonitor_alert_rule"\s+"([^"]+)"\s*\{([^}]*(?:\{[^}]*\}[^}]*)*)\}'
    priority_pattern = r'priority\s*=\s*(\d+)'
    
    priorities = defaultdict(list)
    rules_found = 0
    
    for match in re.finditer(rule_pattern, content, re.DOTALL):
        rule_name = match.group(1)
        rule_content = match.group(2)
        rules_found += 1
        
        # Find priority in this rule
        priority_match = re.search(priority_pattern, rule_content)
        if priority_match:
            priority = int(priority_match.group(1))
            priorities[priority].append(rule_name)
        else:
            print(f"Warning: No priority found for rule '{rule_name}'")
    
    print(f"Found {rules_found} alert rules")
    
    # Check for duplicates
    duplicates_found = False
    for priority, rule_names in priorities.items():
        if len(rule_names) > 1:
            print(f"ERROR: Duplicate priority {priority} found in rules: {', '.join(rule_names)}")
            duplicates_found = True
        else:
            print(f"OK: Priority {priority} - {rule_names[0]}")
    
    return not duplicates_found

if __name__ == "__main__":
    file_path = sys.argv[1] if len(sys.argv) > 1 else "../main.tf"
    
    print(f"Checking priorities in {file_path}...")
    success = check_alert_rule_priorities(file_path)
    
    if success:
        print("\nAll priorities are unique!")
        sys.exit(0)
    else:
        print("\nDuplicate priorities found!")
        sys.exit(1)
