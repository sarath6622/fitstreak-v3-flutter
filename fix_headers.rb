require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

puts "Opening project: #{project_path}"

project.targets.each do |target|
  puts "Processing target: #{target.name}"
  target.build_configurations.each do |config|
    puts "  Processing config: #{config.name}"
    
    # Check if HEADER_SEARCH_PATHS exists
    if config.build_settings['HEADER_SEARCH_PATHS'].nil?
      puts "    HEADER_SEARCH_PATHS missing. Adding it."
      config.build_settings['HEADER_SEARCH_PATHS'] = ['$(inherited)']
    else
      puts "    HEADER_SEARCH_PATHS exists: #{config.build_settings['HEADER_SEARCH_PATHS']}"
      # Ensure $(inherited) is present
      unless config.build_settings['HEADER_SEARCH_PATHS'].include?('$(inherited)')
        puts "    Adding $(inherited) to HEADER_SEARCH_PATHS"
        config.build_settings['HEADER_SEARCH_PATHS'] << '$(inherited)'
      end
    end
  end
end

project.save
puts "Project saved."
