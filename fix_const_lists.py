#!/usr/bin/env python3
"""
Fix const lists/maps/arrays that contain Responsive calls.
These cause "Methods can't be invoked in constant expressions" errors.
"""

import re
import os

def fix_const_lists(file_path):
    """Remove const from lists/maps that contain Responsive."""
    if not os.path.exists(file_path):
        return 0
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original = content
    changes = 0
    
    # Pattern 1: const [ with Responsive inside
    # Replace "const [" with "[" when Responsive is within the list
    lines = content.split('\n')
    fixed = []
    i = 0
    
    while i < len(lines):
        line = lines[i]
        
        # Look for "const [" or "const {"
        if 'const [' in line or 'const {' in line:
            # Look ahead to see if there's Responsive in the next 20 lines or before the closing ] or }
            lookahead_lines = lines[i:min(i+20, len(lines))]
            lookahead = '\n'.join(lookahead_lines)
            
            # Check for closing bracket/brace in lookahead
            close_char = ']' if 'const [' in line else '}'
            close_idx = lookahead.find(close_char)
            
            if close_idx != -1:
                lookahead = lookahead[:close_idx + 1]
            
            if 'Responsive' in lookahead or 'SizedBox' in lookahead or 'Text' in lookahead:
                # Replace const [ with [
                new_line = line.replace('const [', '[').replace('const {', '{')
                if new_line != line:
                    fixed.append(new_line)
                    changes += 1
                    i += 1
                    continue
        
        fixed.append(line)
        i += 1
    
    new_content = '\n'.join(fixed)
    
    if new_content != original:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        return changes
    
    return 0

def main():
    """Fix all affected files."""
    files = [
        'lib/app/user/screens/shop/user_purchase_flow.dart',
        'lib/app/user/screens/visitante/carrito.dart',
        'lib/app/user/screens/dashboard/dashboard_old.dart',
        'lib/app/user/screens/dashboard/dashboard.dart',
    ]
    
    total_changes = 0
    for file_path in files:
        changes = fix_const_lists(file_path)
        if changes > 0:
            print(f"✓ {file_path}: {changes} fixes")
            total_changes += changes
        else:
            print(f"- {file_path}: no changes")
    
    print(f"\n✓ Total fixes: {total_changes}")

if __name__ == '__main__':
    main()
