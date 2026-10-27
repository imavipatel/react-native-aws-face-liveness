
require "json"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

Pod::Spec.new do |s|
  s.name         = "AwsFaceLiveness"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = package["license"]
  s.authors      = package["author"]

  s.platforms    = { :ios => "15.1" }

  s.source       = {
    :git => "https://github.com/imavipatel/react-native-aws-face-liveness.git",
    :tag => "v#{s.version}"
  }

  s.source_files = "ios/**/*.{h,m,mm,swift,cpp}"
  s.private_header_files = "ios/**/*.h"

  # AWS Amplify UI Face Liveness Swift Package
  spm_dependency(
    s,
    url: "https://github.com/aws-amplify/amplify-ui-swift-liveness",
    requirement: {
      kind: "upToNextMajorVersion",
      minimumVersion: "1.4.5"
    },
    products: ["FaceLiveness"]
  )

  install_modules_dependencies(s)
end
