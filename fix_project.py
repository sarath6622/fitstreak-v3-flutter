import sys
import os

project_path = 'ios/Runner.xcodeproj/project.pbxproj'

# IDs to remove
ids_to_remove = [
    '03A3B8BF2ED85C470038E9C8', # Embed Foundation Extensions
    '03A3B8AA2ED85C430038E9C8', # WidgetKit.framework
    '03A3B8AC2ED85C430038E9C8'  # SwiftUI.framework
]

print(f"Processing {project_path}...")

with open(project_path, 'r') as f:
    lines = f.readlines()

new_lines = []
skip_mode = False

for line in lines:
    # Check if we are in a block that needs to be skipped
    if skip_mode:
        if '};' in line:
            skip_mode = False
        continue

    # Check if this line starts a definition of an ID we want to remove
    is_definition = False
    for target_id in ids_to_remove:
        if target_id in line and ' = {' in line:
            print(f"Removing definition for {target_id}")
            skip_mode = True
            is_definition = True
            break
    
    if is_definition:
        continue

    # Check if this line is a reference to an ID we want to remove
    is_reference = False
    for target_id in ids_to_remove:
        if target_id in line:
            print(f"Removing reference to {target_id}")
            is_reference = True
            break
    
    if is_reference:
        continue

    new_lines.append(line)

with open(project_path, 'w') as f:
    f.writelines(new_lines)

print("Done.")
