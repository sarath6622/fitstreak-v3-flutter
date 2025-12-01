require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

puts "Opening project: #{project_path}"

# 1. Remove "Embed Foundation Extensions" build phase from Runner target
runner_target = project.targets.find { |t| t.name == 'Runner' }
if runner_target
  puts "Found Runner target."
  # Find the build phase by name
  embed_extensions_phase = runner_target.build_phases.find { |bp| bp.display_name == 'Embed Foundation Extensions' }
  if embed_extensions_phase
    puts "Removing 'Embed Foundation Extensions' build phase..."
    runner_target.build_phases.delete(embed_extensions_phase)
    embed_extensions_phase.remove_from_project
    puts "Removed."
  else
    puts "'Embed Foundation Extensions' build phase not found in Runner target."
  end
else
  puts "Runner target not found!"
end

# 2. Remove WidgetKit.framework reference
# We look for it in the file references
widget_kit_ref = project.files.find { |f| f.path =~ /WidgetKit\.framework/ }
if widget_kit_ref
  puts "Removing WidgetKit.framework reference..."
  # Remove from any groups it belongs to (usually Frameworks group)
  widget_kit_ref.remove_from_project
  puts "Removed."
else
  puts "WidgetKit.framework reference not found."
end

# 3. Remove SwiftUI.framework reference (often added with WidgetKit)
swiftui_ref = project.files.find { |f| f.path =~ /SwiftUI\.framework/ }
if swiftui_ref
  puts "Removing SwiftUI.framework reference..."
  swiftui_ref.remove_from_project
  puts "Removed."
else
  puts "SwiftUI.framework reference not found."
end

project.save
puts "Project saved."
