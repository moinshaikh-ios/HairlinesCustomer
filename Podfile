# Uncomment the next line to define a global platform for your project
# platform :ios, '9.0'

target 'Hairlines' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for Hairlines

 pod 'Alamofire', '~> 4.4' # Network activity / API Calling
  pod 'ObjectMapper', '~> 3.1' # JSON Mapping
  pod 'AlamofireNetworkActivityIndicator', '~> 2.0'
  pod 'AlamofireImage', '~> 3.1' # Lazy loading of images
  pod 'IQKeyboardManagerSwift'
  pod 'SkyFloatingLabelTextField', '~> 3.0' # Custom TextField
  pod 'SlideMenuControllerSwift', :git => 'https://github.com/dekatotoro/SlideMenuControllerSwift.git'
  pod 'CarbonKit' # Android-like segmented Control
  pod 'GoogleMaps'
  pod 'GooglePlaces'
  pod 'GooglePlacePicker'
  pod 'Cosmos'
  pod 'NVActivityIndicatorView' # Activity Indicators
  pod 'Socket.IO-Client-Swift', '~> 13.1.0' # Socket io
  pod 'FacebookCore'
  pod 'FacebookLogin'
  pod 'ImageSlideshow/Alamofire', '~> 1.6.1'
  pod 'GoogleSignIn'
  pod 'Fabric'
  pod 'Crashlytics'
  pod 'Stripe', '19.0.1' # Payments
  pod 'TwilioVoice', '~> 5.1.1'
  pod 'AWSS3'
  pod 'MultiSlider'
  pod 'Lightbox'
  # pod 'Wormholy'
  # pod 'FirebaseAnalytics'

end

target 'HairlinesStaging' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for HairlinesStaging

pod 'Alamofire', '~> 4.4' # Network activity / API Calling
  pod 'ObjectMapper', '~> 3.1' # JSON Mapping
  pod 'AlamofireNetworkActivityIndicator', '~> 2.0'
  pod 'AlamofireImage', '~> 3.1' # Lazy loading of images
  pod 'IQKeyboardManagerSwift'
  pod 'SkyFloatingLabelTextField', '~> 3.0' # Custom TextField
  pod 'SlideMenuControllerSwift', :git => 'https://github.com/dekatotoro/SlideMenuControllerSwift.git'
  pod 'CarbonKit' # Android-like segmented Control
  pod 'GoogleMaps'
  pod 'GooglePlaces'
  pod 'GooglePlacePicker'
  pod 'Cosmos'
  pod 'NVActivityIndicatorView' # Activity Indicators
  pod 'Socket.IO-Client-Swift', '~> 13.1.0' # Socket io
  pod 'FacebookCore'
  pod 'FacebookLogin'
  pod 'ImageSlideshow/Alamofire', '~> 1.6.1'
  pod 'GoogleSignIn'
  pod 'Fabric'
  pod 'Crashlytics'
  pod 'Stripe', '19.0.1' # Payments
  pod 'TwilioVoice', '~> 5.1.1'
  pod 'AWSS3'
  pod 'MultiSlider'
  pod 'Lightbox'
  # pod 'Wormholy'
  # pod 'FirebaseAnalytics'

end


post_install do |installer|
  installer.generated_projects.each do |project|
    project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
        config.build_settings['EXCLUDED_ARCHS[sdk=iphonesimulator*]'] = 'arm64'
        config.build_settings['ONLY_ACTIVE_ARCH'] = 'NO'
      end
    end
  end
end
