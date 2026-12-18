## 1.3.2

* Fixed the remark flow not reopening after it was shown once, when another SDK in the app also swizzles `viewDidDisappear`.
* New releases are published to the AppsOnAir specs repo instead of CocoaPods Trunk. Add these lines to the top of your `Podfile`:
    ```ruby
    source 'https://github.com/apps-on-air/cocoapods-specs.git'
    source 'https://cdn.cocoapods.org/'
    ```

## 1.3.1

* Updated `AppsOnAir-Core` dependency to 1.3.0 (iOS 27 support; drops ReachabilitySwift in favour of `NWPathMonitor`).
* Updated `LWPhotoEditor` dependency to 0.3.0 (iOS 27 support, minimum iOS 15.0), so `pod lib lint` passes on Xcode 27.
* Removed the `Toast-Swift`, `iOSDropDown` and `IQKeyboardToolbarManager` dependencies in favour of native UIKit:
    * Toast messages use a built-in toast view.
    * The remark type picker uses a native `UIButton` menu.
    * The description field has a Done button above the keyboard, and tapping outside it hides the keyboard.
* The SDK no longer enables `IQKeyboardToolbarManager` across the host app. Apps that relied on its keyboard toolbar for their own text fields should add `IQKeyboardManager` themselves.

## 1.3.0

* Raised minimum deployment target to iOS 15.0, as Xcode 27 no longer builds for older versions.
* Added support for iOS 27 SDK: picks the active window scene for screenshots and theme detection, and the example app now uses the UIScene lifecycle.

## 1.2.3

* Added optional `shakeSensitivity` parameter to `initialize` (`veryLow`, `low`, `medium`, `high`, `veryHigh`) to control how hard the device must be shaken to open the feedback screen.
* Updated SPM `AppsOnAir-Core` dependency to allow versions from 1.2.0.
* Added unit tests for the SDK.

## 1.2.2

* Updated `AppsOnAir-Core` dependency constraint to allow versions >= 1.1.1

## 1.2.1

* Minor improvements

## 1.2.0

* Added support for Swift Package Manager (SPM).

## 1.1.2

* Introduced `onRemarkResponse` feedback listener in initialize method to process success and failure responses.

## 1.1.1

* Dependency upgrade 
* Minor improvements

## 1.1.0

* Dependency upgrade 
* Minor improvements

## 1.0.4

* Dependency upgrade
* Minor improvements

## 1.0.3

* Dependency upgrade
* Minor improvements

## 1.0.2

**Breaking Changes:**

* Dependency upgrade
* Added additional device information (theme, permissions, locale, etc.).

* Remove `extraPayload` params in `addRemark()` methods and create separate `setAdditionalMetaData()` method for adding/updating the additional details.

## 1.0.1

* Replaced the `ZLImageEditor` pod with `LWPhotoEditor`
* Dependency upgrade
* Minor improvements

## 1.0.0

**Breaking Changes:**

* The app remark feature now works on iOS 14.0 and later, enhancing performance and stability.
    * Set the minimum deployment target to iOS 14.0
    * Replaced the `IQKeyboardManagerSwift` pod with `IQKeyboardToolbarManager`

## 0.3.0

* Remove device info from module and used from core library and optimized used of options param.

## 0.2.0

* React native param issue fixed(Swipe params)

## 0.1.0

* Initial Release