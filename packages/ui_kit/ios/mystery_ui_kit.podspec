Pod::Spec.new do |s|
  s.name             = 'mystery_ui_kit'
  s.version          = '0.2.1'
  s.summary          = 'Native UIKit / Liquid Glass host for mystery_ui_kit.'
  s.description      = 'Genuine UIKit native host for mystery_ui_kit on iOS.'
  s.homepage         = 'https://github.com/mystery012728/Ui_Kit'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'UI_KIT Contributors' => 'rajghag12728@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'mystery_ui_kit/Sources/mystery_ui_kit/**/*.{swift,h,m}'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
