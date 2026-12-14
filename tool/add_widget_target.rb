# Adds the FocusWidget extension (home screen widget + Live Activity) to the
# iOS project. Run once from the repo root: ruby tool/add_widget_target.rb
require 'xcodeproj'

project = Xcodeproj::Project.open('ios/Runner.xcodeproj')
abort('FocusWidget already exists') if project.targets.any? { |t| t.name == 'FocusWidget' }
runner = project.targets.find { |t| t.name == 'Runner' }

group = project.main_group.new_group('FocusWidget', 'FocusWidget')
widget_file = group.new_file('FocusWidget.swift')
attrs_file = group.new_file('FocusAttributes.swift')
group.new_file('Info.plist')
group.new_file('FocusWidget.entitlements')

target = project.new_target(:app_extension, 'FocusWidget', :ios, '16.2')
target.add_file_references([widget_file, attrs_file])
runner.add_file_references([attrs_file])

flutter = project.main_group['Flutter']
target.build_configurations.each do |c|
  runner_conf = runner.build_configurations.find { |r| r.name == c.name }
  c.base_configuration_reference = runner_conf.base_configuration_reference
  s = c.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'app.studymate.studyMate.FocusWidget'
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['INFOPLIST_FILE'] = 'FocusWidget/Info.plist'
  s['CODE_SIGN_ENTITLEMENTS'] = 'FocusWidget/FocusWidget.entitlements'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['DEVELOPMENT_TEAM'] = '45WA2RMHWK'
  s['SWIFT_VERSION'] = '5.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '16.2'
  s['SKIP_INSTALL'] = 'YES'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  s['ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME'] = 'AccentColor'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
end
flutter # keep rubocop quiet about the unused lookup

# Embed the extension in the app, before Flutter's own script phases.
runner.add_dependency(target)
embed = runner.new_copy_files_build_phase('Embed Foundation Extensions')
embed.dst_subfolder_spec = '13' # PlugIns
build_file = embed.add_file_reference(target.product_reference, true)
build_file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
phases = runner.build_phases
phases.delete(embed)
resources = phases.index { |p| p.is_a?(Xcodeproj::Project::Object::PBXResourcesBuildPhase) }
phases.insert(resources + 1, embed)

project.save
puts 'FocusWidget added'
