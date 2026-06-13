Pod::Spec.new do |s|
  s.name             = 'ad_signals_core'
  s.version          = '0.0.1'
  s.summary          = '用于读取广告标识、UA、Bundle ID 和 IP 地址的 Flutter 插件。'
  s.description      = <<-DESC
用于在 iOS 上读取 IDFV、IDFA、UA、Bundle ID 和本机 IP 地址的 Flutter 插件。
                       DESC
  s.homepage         = 'https://pub.dev/packages/ad_signals_core'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'ad_signals_core authors' => 'authors@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # Flutter.framework 不包含 i386 架构切片。
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
