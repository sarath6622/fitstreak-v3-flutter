require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Find the Runner group
group = project.main_group.find_subpath(File.join('Runner'), true)
group.set_source_tree('SOURCE_ROOT')

# Get the file reference (or create it)
file_ref = group.new_reference('GoogleService-Info.plist')

# Find the Runner target
target = project.targets.find { |t| t.name == 'Runner' }

# Add to Copy Bundle Resources phase
target.add_resources([file_ref])

project.save

puts "Successfully added GoogleService-Info.plist to Runner target."
