#!/usr/bin/env python3
"""
Fix Dart compile errors where const TextStyle/SizedBox contain Responsive calls.
Dart requires const expressions to be evaluated at compile-time, but Responsive
functions require runtime context. Solution: remove const from these declarations.
"""

import re
import os
import sys

# Error patterns to fix
FIXES = [
    # Pattern 1: const TextStyle with Responsive.fontSize
    (
        r'(\s+)const TextStyle\(',
        r'\1TextStyle(',
        'TextStyle containing Responsive'
    ),
    # Pattern 2: const SizedBox with Responsive calls
    (
        r'(\s+)const SizedBox\(',
        r'\1SizedBox(',
        'SizedBox containing Responsive'
    ),
    # Pattern 3: const Center/Padding/etc with Responsive children
    (
        r'(\s+)const (Center|Padding|Column|Row|Container)\(\s*child: (Text|SizedBox)\(',
        r'\1\2(\n\3child: \3(',
        'Container with Responsive child'
    ),
]

def fix_file(file_path):
    """Fix a single Dart file."""
    if not os.path.exists(file_path):
        print(f"  ✗ File not found: {file_path}")
        return False
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original_content = content
    changes = 0
    
    # Fix 1: const TextStyle(...Responsive...)
    # Find const TextStyle that has Responsive somewhere in its block
    lines = content.split('\n')
    fixed_lines = []
    i = 0
    while i < len(lines):
        line = lines[i]
        
        # Check if this line has "const TextStyle("
        if 'const TextStyle(' in line and 'Responsive' in '\n'.join(lines[i:min(i+10, len(lines))]):
            # Replace const TextStyle with TextStyle
            new_line = line.replace('const TextStyle(', 'TextStyle(')
            if new_line != line:
                print(f"    Line {i+1}: Remove const from TextStyle")
                fixed_lines.append(new_line)
                changes += 1
                i += 1
                continue
        
        # Check if this line has "const SizedBox(" and next lines have Responsive
        if 'const SizedBox(' in line and 'Responsive' in '\n'.join(lines[i:min(i+5, len(lines))]):
            new_line = line.replace('const SizedBox(', 'SizedBox(')
            if new_line != line:
                print(f"    Line {i+1}: Remove const from SizedBox")
                fixed_lines.append(new_line)
                changes += 1
                i += 1
                continue
        
        # Check if this line has "const Text(" and next lines have TextStyle(...Responsive...)
        if 'const Text(' in line and 'TextStyle(' in '\n'.join(lines[i:min(i+10, len(lines))]) and 'Responsive' in '\n'.join(lines[i:min(i+10, len(lines))]):
            new_line = line.replace('const Text(', 'Text(')
            if new_line != line:
                print(f"    Line {i+1}: Remove const from Text with Responsive style")
                fixed_lines.append(new_line)
                changes += 1
                i += 1
                continue
        
        # Check if this line has "const Center(" and next lines have Responsive
        if 'const Center(' in line and 'Responsive' in '\n'.join(lines[i:min(i+10, len(lines))]):
            new_line = line.replace('const Center(', 'Center(')
            if new_line != line:
                print(f"    Line {i+1}: Remove const from Center")
                fixed_lines.append(new_line)
                changes += 1
                i += 1
                continue
        
        # Check if this line has "const Padding(" and next lines have Responsive
        if 'const Padding(' in line and 'Responsive' in '\n'.join(lines[i:min(i+10, len(lines))]):
            new_line = line.replace('const Padding(', 'Padding(')
            if new_line != line:
                print(f"    Line {i+1}: Remove const from Padding")
                fixed_lines.append(new_line)
                changes += 1
                i += 1
                continue
        
        fixed_lines.append(line)
        i += 1
    
    new_content = '\n'.join(fixed_lines)
    
    if new_content != original_content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"  ✓ Fixed {changes} issues")
        return True
    else:
        print(f"  - No changes needed")
        return False

def main():
    """Fix all Dart files with Responsive errors."""
    
    files_to_fix = [
        'lib/app/user/screens/chatbot/chatbot_screen.dart',
        'lib/app/user/screens/login/login_admin/login_admin_screen.dart',
        'lib/app/user/screens/login/login_user/login_user_screen.dart',
        'lib/app/user/screens/login/login_user/sign_up_user_screen.dart',
        'lib/app/user/screens/login/login_user/password_screen.dart',
        'lib/app/user/screens/login/select_user_screen.dart',
        'lib/app/user/screens/shop/principal_main_screen.dart',
        'lib/app/user/screens/shop/user_purchase_flow.dart',
        'lib/app/user/screens/shop/product_detail.dart',
        'lib/app/user/screens/shop/carrito_screen.dart',
        'lib/app/user/screens/shop/alert_screen.dart',
        'lib/app/user/screens/visitante/carrito.dart',
        'lib/app/user/screens/visitante/visitante.dart',
        'lib/app/user/screens/dashboard/settings_page.dart',
        'lib/app/user/screens/dashboard/profile_view.dart',
    ]
    
    total_fixed = 0
    for file_path in files_to_fix:
        print(f"Fixing {file_path}...")
        if fix_file(file_path):
            total_fixed += 1
    
    print(f"\n✓ Fixed {total_fixed}/{len(files_to_fix)} files")

if __name__ == '__main__':
    main()
