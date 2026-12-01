#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint flutter_oewa.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'flutter_oewa'
  s.version          = '1.1.0'
  s.summary          = 'A flutter package wrapper around the OEWA Android and iOS SDKs.'
  s.description      = <<-DESC
A flutter package wrapper around the OEWA Android and iOS SDKs.
                       DESC
  s.homepage         = 'https://marqably.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Simon Auer' => 'simon.auer@marqably.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'flutter_oewa/Sources/flutter_oewa/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  s.preserve_paths = 'flutter_oewa/Frameworks/INFOnlineLibrary.xcframework'
  s.vendored_frameworks = 'flutter_oewa/Frameworks/INFOnlineLibrary.xcframework'
  s.resource_bundles = {'flutter_oewa_privacy' => ['flutter_oewa/Sources/flutter_oewa/PrivacyInfo.xcprivacy']}
end
