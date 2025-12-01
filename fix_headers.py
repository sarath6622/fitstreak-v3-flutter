import sys
import os

project_path = 'ios/Runner.xcodeproj/project.pbxproj'

print(f"Processing {project_path}...")

with open(project_path, 'r') as f:
    lines = f.readlines()

new_lines = []
in_build_settings = False
header_search_paths_found = False
build_settings_indent = ""

for i, line in enumerate(lines):
    if 'buildSettings = {' in line:
        in_build_settings = True
        header_search_paths_found = False
        # Capture indentation
        build_settings_indent = line.split('buildSettings')[0] + "\t"
        new_lines.append(line)
        continue

    if in_build_settings:
        if 'HEADER_SEARCH_PATHS' in line:
            header_search_paths_found = True
        
        if '};' in line:
            # End of buildSettings
            if not header_search_paths_found:
                print("Adding HEADER_SEARCH_PATHS...")
                new_lines.append(f'{build_settings_indent}HEADER_SEARCH_PATHS = (\n')
                new_lines.append(f'{build_settings_indent}\t"$(inherited)",\n')
                new_lines.append(f'{build_settings_indent});\n')
            in_build_settings = False
        
    new_lines.append(line)

with open(project_path, 'w') as f:
    f.writelines(new_lines)

print("Done.")
