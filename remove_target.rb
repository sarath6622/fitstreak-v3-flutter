require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

target_name = 'FitstreakWidgetExtension'
target = project.targets.find { |t| t.name == target_name }

if target
  puts "Removing target #{target_name}..."
  target.remove_from_project
  project.save
  puts "Target removed."
else
  puts "Target #{target_name} not found."
end
