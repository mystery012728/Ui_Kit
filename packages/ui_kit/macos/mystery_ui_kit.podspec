Pod::Spec.new do |s|
  s.name             = 'mystery_ui_kit'
  s.version          = '0.2.1'
  s.summary          = 'Native AppKit host for mystery_ui_kit.'
  s.description      = 'Genuine AppKit native host for mystery_ui_kit on macOS.'
  s.homepage         = 'https://github.com/mystery012728/Ui_Kit'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'UI_KIT Contributors' => 'rajghag12728@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'mystery_ui_kit/Sources/mystery_ui_kit/**/*.{swift,h,m}'
  s.dependency 'FlutterMacOS'
  s.platform = :osx, '10.15'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
