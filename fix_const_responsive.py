#!/usr/bin/env python3
"""
Fix remaining Dart const errors where TextStyle/SizedBox etc contain Responsive calls
within const constructors (like const Text, const Padding, etc).
"""

import re
import os

def fix_const_wrapper_errors(file_path):
    """Fix const wrappers that contain non-const children with Responsive."""
    if not os.path.exists(file_path):
        return False
    
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    original_lines = lines.copy()
    i = 0
    
    while i < len(lines):
        line = lines[i]
        
        # Check for patterns like:
        # const Text(... style: TextStyle(...Responsive...)...)
        # const Padding(padding: Responsive...)
        # const SizedBox(width: Responsive...)
        # const Container(child: ..., padding: Responsive...)
        
        # Look ahead for Responsive usage
        lookahead = ''.join(lines[i:min(i+15, len(lines))])
        
        # Pattern 1: const Text with style containing Responsive
        if 'const Text(' in line and 'style:' in lookahead and 'Responsive' in lookahead:
            new_line = line.replace('const Text(', 'Text(')
            if new_line != line:
                lines[i] = new_line
                i += 1
                continue
        
        # Pattern 2: const Padding with Responsive padding
        if 'const Padding(' in line and 'Responsive' in lookahead:
            new_line = line.replace('const Padding(', 'Padding(')
            if new_line != line:
                lines[i] = new_line
                i += 1
                continue
        
        # Pattern 3: const SizedBox with Responsive width/height
        if 'const SizedBox(' in line and 'Responsive' in lookahead:
            new_line = line.replace('const SizedBox(', 'SizedBox(')
            if new_line != line:
                lines[i] = new_line
                i += 1
                continue
        
        # Pattern 4: const Container with Responsive
        if 'const Container(' in line and 'Responsive' in lookahead:
            new_line = line.replace('const Container(', 'Container(')
            if new_line != line:
                lines[i] = new_line
                i += 1
                continue
        
        # Pattern 5: const Column/Row with Responsive
        if 'const Column(' in line and 'Responsive' in lookahead:
            new_line = line.replace('const Column(', 'Column(')
            if new_line != line:
                lines[i] = new_line
                i += 1
                continue
        
        if 'const Row(' in line and 'Responsive' in lookahead:
            new_line = line.replace('const Row(', 'Row(')
            if new_line != line:
                lines[i] = new_line
                i += 1
                continue
        
        i += 1
    
    # Check if anything changed
    if lines != original_lines:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.writelines(lines)
        return True
    
    return False

def main():
    """Fix all Dart files with const/Responsive conflicts."""
    
    files_to_fix = [
        'lib/app/user/screens/chatbot/chatbot_screen.dart',
        'lib/app/user/screens/shop/user_purchase_flow.dart',
        'lib/app/user/screens/visitante/carrito.dart',
        'lib/app/user/screens/visitante/visitante.dart',
        'lib/app/user/screens/dashboard/profile_view.dart',
        'lib/app/user/screens/dashboard/notifications_page.dart',
        'lib/app/user/screens/dashboard/dashboard_old.dart',
        'lib/app/user/screens/dashboard/dashboard.dart',
    ]
    
    fixed_count = 0
    for file_path in files_to_fix:
        if fix_const_wrapper_errors(file_path):
            print(f"✓ Fixed: {file_path}")
            fixed_count += 1
        else:
            print(f"- No changes: {file_path}")
    
    print(f"\n✓ Fixed {fixed_count}/{len(files_to_fix)} files")

if __name__ == '__main__':
    main()
