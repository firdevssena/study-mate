# Dev only: adds PrivacyInfo.xcprivacy to the Runner and FocusWidget targets.
#   ruby tool/add_privacy_manifests.rb
require 'xcodeproj'
project = Xcodeproj::Project.open(File.join(__dir__, '../ios/Runner.xcodeproj'))
{ 'Runner' => 'Runner', 'FocusWidget' => 'FocusWidget' }.each do |target_name, group_name|
  target = project.targets.find { |t| t.name == target_name } or next
  group = project.main_group.children.find { |g| g.display_name == group_name } or next
  next if group.files.any? { |f| f.path.to_s.end_with?('PrivacyInfo.xcprivacy') }
  ref = group.new_reference('PrivacyInfo.xcprivacy')
  target.resources_build_phase.add_file_reference(ref)
  puts "added to #{target_name}"
end
project.save
