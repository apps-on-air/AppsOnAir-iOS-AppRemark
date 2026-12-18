# AppsOnAir-AppRemark

[![Version](https://img.shields.io/cocoapods/v/AppsOnAir-AppRemark.svg?style=flat)](https://cocoapods.org/pods/AppsOnAir-AppRemark)
[![License](https://img.shields.io/cocoapods/l/AppsOnAir-AppRemark.svg?style=flat)](https://cocoapods.org/pods/AppsOnAir-AppRemark)

## Overview

AppsOnAir-AppRemark simplifies feedback collection, allowing users to report bugs and suggestions with a shake or a button action. It captures screenshots and descriptions in a customizable interface.

## Installation

### CocoaPods

AppsOnAir-AppRemark is available through [CocoaPods](https://cocoapods.org). CocoaPods Trunk became
read-only on 2 December 2026, so new versions are published to the
[AppsOnAir specs repo](https://github.com/apps-on-air/cocoapods-specs). Add **both** `source`
lines to the top of your Podfile (once a Podfile declares any `source`, CocoaPods stops adding
Trunk on its own, and your other pods need it), then add the pod:

```ruby
source 'https://github.com/apps-on-air/cocoapods-specs.git'
source 'https://cdn.cocoapods.org/'

pod 'AppsOnAir-AppRemark'
```

Then run `pod install --repo-update`.

### Swift Package Manager

AppsOnAir-AppRemark is also available through [Swift Package Manager](https://swift.org/package-manager/).

**Using Xcode:**

1. In Xcode, go to **File > Add Package Dependencies...**
2. Enter the repository URL:
   ```
   https://github.com/apps-on-air/AppsOnAir-iOS-AppRemark.git
   ```
3. Select the version rule (e.g. **Up to Next Major**) and click **Add Package**.
4. Select the `AppsOnAir-AppRemark` product and add it to your target.

**Using `Package.swift`:**

Add the following dependency to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/apps-on-air/AppsOnAir-iOS-AppRemark.git", from: "1.2.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "AppsOnAir-AppRemark", package: "AppsOnAir-iOS-AppRemark")
        ]
    )
]
```

## Requirements

Minimum deployment target: 15.0


## USAGE 
Add application id in your app info.plist file.
```xml
<key>AppsonairAppId</key>
<string>XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX</string>
```
how to get application id for more details check this [URL](https://documentation.appsonair.com/Mobile-Quickstart/ios-sdk-setup)

This pod requires photo permissions. Add the following usage description to your Info.plist:


```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>$(PRODUCT_NAME) need permission to choose image from gallery for App Remark feature.</string>
```

## 1. Automatically Opening Feedback Screen at App Launch
### Firstly, import AppsOnAir_AppRemark in appDelegate

Swift / SwiftUI
```swift
import AppsOnAir_AppRemark
```
Objective-c

```swift
#import "AppsOnAir_AppRemark-Swift.h"
```

### App-Remark Implement Code

Swift / SwiftUI
```swift
@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?
    let appRemarkService = AppRemarkService.shared

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // help to initialize remark services and customized the screen also using optional
        appRemarkService.initialize(shakeGestureEnable: true,options: ["appBarBackgroundColor":"DAF7A6"]) { remarkInfo in
            // write the code for handling success and failure case
        }
        return true
    }
}
```

Objective-c
```swift
#import "AppDelegate.h"
#import "AppsOnAir_AppRemark-Swift.h"



@interface AppDelegate ()
@property (nonatomic, strong) AppRemarkService *appRemarkService;
@end

@implementation AppDelegate


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
       
    // App Remark Class instance create
    self.appRemarkService = [AppRemarkService shared];
    
    // Help to initialize remark services and customized the screen also using optional
    [self.appRemarkService initializeWithShakeGestureEnable:true options:@{@"appBarBackgroundColor": @"DAF7A6"} onRemarkResponse:^(NSDictionary<NSString *,id> * remarkInfo) {
        // write the code for handling success and failure case
    }];
    // Override point for customization after application launch.
    return YES;
}

```

### Shake Sensitivity

`shakeSensitivity` controls how hard the device must be shaken to open the feedback screen. It is optional: when it is not passed, the iOS system shake gesture is used, same as previous versions.

| Value       | Description                                                  |
|:------------|:-------------------------------------------------------------|
| `.veryLow`  | Needs a very hard, deliberate shake                          |
| `.low`      | Needs a firm shake, useful for apps used on the move         |
| `.medium`   | Needs a normal shake                                         |
| `.high`     | Triggers on a light shake                                    |
| `.veryHigh` | Triggers on a very light shake, useful for testers           |

Swift / SwiftUI
```swift
appRemarkService.initialize(shakeGestureEnable: true, options: ["appBarBackgroundColor":"DAF7A6"], shakeSensitivity: .high) { remarkInfo in
    // write the code for handling success and failure case
}
```

Objective-c
```swift
[self.appRemarkService initializeWithShakeGestureEnable:true options:@{@"appBarBackgroundColor": @"DAF7A6"} shakeSensitivity:ShakeSensitivityHigh onRemarkResponse:^(NSDictionary<NSString *,id> * remarkInfo) {
    // write the code for handling success and failure case
}];
```

To change the sensitivity later (for example from your app settings), call `setShakeSensitivity`. It applies to the next shake, also when `initialize` was called without `shakeSensitivity`.

Swift / SwiftUI
```swift
AppRemarkService.shared.setShakeSensitivity(.low)
```

Objective-c
```swift
[[AppRemarkService shared] setShakeSensitivity:ShakeSensitivityLow];
```

>Note: On the iOS Simulator there is no accelerometer, so `shakeSensitivity` is ignored there and Device > Shake (⌃⌘Z) opens the feedback screen.

## 2.Manually Triggering Feedback Screen from Any Code
You can also trigger the feedback screen manually, such as from a button action:
### Firstly, import AppsOnAir_AppRemark in your ViewController file or swift code file

Swift / SwiftUI
```swift
import AppsOnAir_AppRemark
```
Objective-c

```swift
#import "AppsOnAir_AppRemark-Swift.h"
```

### App-Remark Implement Code

Swift / SwiftUI
```swift
class ViewController: UIViewController {
    let appRemarkService = AppRemarkService.shared
  
    override func viewDidLoad() {
        super.viewDidLoad()
       
            
        let button = UIButton(type: .system)
                button.setTitle("Button", for: .normal)
                button.backgroundColor = .systemBlue
                button.setTitleColor(.white, for: .normal)
                button.layer.cornerRadius = 10
                
                // Set button frame (size and position)
                button.frame = CGRect(x: 100, y: 200, width: 150, height: 50)
                
                // Add target for onPressed (TouchUpInside)
                button.addTarget(self, action: #selector(buttonPressed), for: .touchUpInside)
                
                // Add the button to the view
                self.view.addSubview(button)
          }
    
          // Define the action when button is pressed
           @objc func buttonPressed() {
               // Help to open the manually open feedback screen 
               appRemarkService.addRemark()
           }


    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }

}
```

Objective-c
```swift
#import "ViewController.h"
#import "AppsOnAir_AppRemark-Swift.h"


@interface ViewController ()
@property (nonatomic, strong) AppRemarkService *appRemarkService;
@end


@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.appRemarkService = [AppRemarkService shared];
    // Create a UIButton programmatically
       UIButton *ctaButton = [UIButton buttonWithType:UIButtonTypeSystem];
       
       // Set button title
       [ctaButton setTitle:@"Open Remark Screen" forState:UIControlStateNormal];
       
       // Set button frame (position and size)
       ctaButton.frame = CGRectMake(100, 200, 200, 50);
       
       // Add target-action for button tap
       [ctaButton addTarget:self action:@selector(openNextScreen) forControlEvents:UIControlEventTouchUpInside];
       
       // Add button to the view
       [self.view addSubview:ctaButton];
}
- (void)openNextScreen {
     // Help to open the manually open feedback screen 
    [self.appRemarkService addRemark];
}


```

### 3. Follow this step to send your customize payload, which you want to save in order to monitor your app.

Users have to pass "extraPayload" inform of Map, which contains key-value pair of user's additional meta-data.

### App-Remark Implement Code

Swift / SwiftUI
```swift
@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?
    let appRemarkService = AppRemarkService.shared

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    
        appRemarkService.setAdditionalMetaData(extraPayload: ["UserID":"UserID"])
        return true
    }
}
```

Objective-c
```swift
#import "AppDelegate.h"
#import "AppsOnAir_AppRemark-Swift.h"



@interface AppDelegate ()
@property (nonatomic, strong) AppRemarkService *appRemarkService;
@end

@implementation AppDelegate


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
       
    // App Remark Class instance create
    self.appRemarkService = [AppRemarkService shared];
    
    [self.appRemarkService setAdditionalMetaDataWithExtraPayload:@{@"UserID":@"UserID"}];
    
    // Override point for customization after application launch.
    return YES;
}

```

Note: Call the setAdditionalMetaData method whenever you want to add or update details

## Change properties (optional)
Here are the available options (optional) and these options will help you customize your app to look better and feel more polished:

| No. | Option Name                  | Data Type  | Description                                          |
|-----|------------------------------|------------|------------------------------------------------------|
| 1   | appBarBackgroundColor       | `String`   | Sets the navigation bar background color (Hex value). |
| 2   | appBarTitleText             | `String`   | Sets the navigation bar title text.                 |
| 3   | appBarTitleColor            | `String`   | Sets the navigation bar title color (Hex value).     |
| 4   | pageBackgroundColor         | `String`   | Sets the page background color (Hex value).          |
| 5   | remarkTypeLabelText         | `String`   | Sets the label ticket text.                         |
| 6   | labelColor                  | `String`   | Sets the label ticket text color.                   |
| 7   | inputTextColor              | `String`   | Sets the input field text color.                    |
| 8   | hintColor                   | `String`   | Sets the input field hint text color.               |
| 9   | descriptionMaxLength        | `Int`      | Sets the character limit for the description field (default 255). |
| 10  | descriptionLabelText        | `String`   | Sets the description label text.                    |
| 11  | descriptionHintText         | `String`   | Sets the description hint text.                     |
| 12  | buttonText                  | `String`   | Sets the submit button text.                        |
| 13  | buttonTextColor             | `String`   | Sets the submit button text color.                  |
| 14  | buttonBackgroundColor       | `String`   | Sets the submit button background color.            |


## Documentation
more detail refer this [documentation](https://documentation.appsonair.com/MobileQuickstart/GettingStarted).
## Author

devtools-logicwind, devtools@logicwind.com

## License

AppsOnAir-AppRemark is available under the MIT license. See the LICENSE file for more info.
