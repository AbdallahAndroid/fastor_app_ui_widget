#بسم الله الرحمن الرحيم

* date update: 2026-12-15


# Notification handler when click


# Flutter setup — step by step

## FCM get counter notification unread

* once there is message received from FCM, redownload the counter from server
``` 
  Future refreshNotificationBadgeCounter() async {
    Log.i( "fcm - refreshNotificationBadgeCounter() - contextFcm: " + contextFcm.toString() );
    if( contextFcm == null ) return;
    NotificationsCubit.get( contextFcm).getCounter(); 
  }

```

## Handle on click notification :

* at file "fcm_navigation.dart" found method called "chooseSwitchPage()"
* when using go_router navigation, you need to keep the shell navigation branches keep show
```

  /// FCM steps to open chat detail screen:
  /// 1- switch to the first shell branch "My Requests" tab 
  /// 2- open screen detail for single order ValuationRequestsScreen 
  Future<void> openMyRequestsFromNotification(
      int valuationOrderId,
  ) async {
    final chatFcmArgs = ValuationRequestDetailsArgs(
      openChat: true,
      requestId: valuationOrderId,
    );
    Log.i("AppNavigation - openMyRequestsFromNotification() - chatFcmArgs: $chatFcmArgs");
    final switched = read<BottomNavigationCubit>().goToBranch(
      BottomNavigationCubit.requestsTabIndex,
      initialLocation: true,
      chatFcmArgs: chatFcmArgs,
    );
    if (switched) return;
    Log.i("AppNavigation - openMyRequestsFromNotification() - no shell - push details directly");
    await pushValuationRequestDetails(chatFcmArgs);
  }
```

## at main method
```
    WidgetsFlutterBinding.ensureInitialized();
    var options = DefaultFirebaseOptions.currentPlatform;
    Log.i("main() - DefaultFirebaseOptions: $options");
    await Firebase.initializeApp(
      options: options,
    );
    await setupFcmFromMainMethod();
```

## at myapp

``` 

class MyAppState extends State<MyApp>  with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((t) {
      if (GlobalApp.getContexts() != null) {
        FcmService.instance.setup(GlobalApp.getContexts()!);
      }
    });
    WidgetsBinding.instance.addObserver(this);
  }


  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Log.i("fcm - MyAppState - didChangeAppLifecycleState");
      isStateFromTerminated = false;
    }
  }
```

##  Navigation Home Page

```
  @override
  void initState() {
    super.initState();
    loadHomeData();
    WidgetsBinding.instance.addPostFrameCallback((_) { 
      FcmService.instance.setup(context);
    });
  }
```

## Auth Subscription:

* After Login need to make subscribe to this user id
```
FCMSubscribe.subscribe( userId )
```

* after sign out 
```
FCMSubscribe.removeSubscribe( userId )
```

----

----

# Android setup — step by step

### in Manfiest Android
* under <Manifest> tag
```
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

* under <Application> tag
```

            <!-- abdo : notification -->
            <meta-data
                android:name="com.google.firebase.messaging.default_notification_channel_id"
                android:value="high_importance_channel"/>


            <meta-data
                android:name="com.google.firebase.messaging.default_notification_icon"
                android:resource="@drawable/notification_icon" />
            <meta-data
                android:name="com.google.firebase.messaging.default_notification_color"
                android:resource="@color/notification_icon_color"  />
 
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"         />

            <meta-data
                android:name="firebase_messaging_auto_init_enabled"
                android:value="false" />
            <meta-data
                android:name="firebase_analytics_collection_enabled"
                android:value="false" />
                
                         <!-- abdo : notification end -->
```

###  Resource

1. Drawable Res folder, putting image logo notification size 24 * 24 px

```
//found in android/src/main/res/drawable/notification_icon.png
```

2. Color Res folder, putting color notification

* create file `android/app/src/main/res/values/colors.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- abdo : notification - FCM small icon tint (app primary #5B44CC) -->
    <color name="notification_icon_color">#5B44CC</color>
</resources>
```

### SSH For Android

1. get android key
```
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

```

2. add to firebase console android app

### Android release jks file :

1. get android key
* how to get  fingerprint sha for jks path - jks
```
/Users/abdallahandroid/Project-flutter-dafa/Maqsafy/wk/Maqsafy_Flutter_App/android/app/fastor_app_ui_widget_egypt.jks

```
* generate by path
```
cd /Users/abdallahandroid/Project-flutter-dafa/Maqsafy/wk/Maqsafy_Flutter_App/android/app 
keytool -list -v -keystore fastor_app_ui_widget_egypt.jks -alias <your-alias> -storepass <store-password> -keypass <key-password>

```
 
----

----

# iOS setup — step by step

Packages used: `firebase_core 4.15.0`, `firebase_messaging 16.7.0`,
`flutter_local_notifications ^22.3.0` (see `pubspec.yaml`).

## Status in this repo (checked 2026-12-15)

| Step | Status |
|---|---|
| 1. APNs Auth Key (.p8) uploaded to Firebase | ❓ check in Firebase Console |
| 2. `ios/Runner/GoogleService-Info.plist` in Runner target | ✅ done |
| 2b. Beta plist `ios/flavors/beta/GoogleService-Info.plist` used by the beta build | ❌ not wired: only `Runner/GoogleService-Info.plist` is bundled |
| 3. Push Notifications capability (`Runner.entitlements` + `aps-environment`) | ❌ missing: no `.entitlements` file in `ios/Runner` |
| 4. Background Modes → Remote notifications (`UIBackgroundModes`) | ❌ missing in `Info.plist` |
| 5. `AppDelegate.swift`: `UNUserNotificationCenter` delegate | ✅ done |
| 6. Podfile `platform :ios, '15.0'` | ✅ done |
| 7. Dart permission request + foreground presentation options | ✅ done (`FcmService._requestPermission`, `_badgeSetting`) |
| 8. Wait for APNs token before `getToken()` | ❌ missing in `FcmService` |

## 1. Apple Developer + Firebase Console

1. developer.apple.com → Certificates, IDs & Profiles → **Identifiers** → the app's
   bundle id → enable **Push Notifications** → Save.
2. **Keys** → **+** → tick **Apple Push Notifications service (APNs)** → download
   the `.p8` file (it can be downloaded only once). Note the **Key ID**.
3. Note your **Team ID** (top-right of the developer account / Membership page).
4. Firebase Console → Project settings → **Cloud Messaging** → *Apple app
   configuration* → **APNs Authentication Key** → Upload the `.p8`, Key ID and
   Team ID. Do this for **every** Firebase project (prod and beta).
5. Regenerate the provisioning profiles (or let Xcode "Automatically manage
   signing" do it) so they include the push entitlement.

## 2. GoogleService-Info.plist

- Download it from Firebase Console → Project settings → your iOS app.
- Put it at `ios/Runner/GoogleService-Info.plist` and add it to the **Runner**
  target (Xcode → drag into `Runner`, tick *Copy items if needed* + target
  *Runner*). Its `BUNDLE_ID` must match the target's bundle id.
- Flavors: `ios/flavors/beta/GoogleService-Info.plist` exists but nothing copies
  it into the app. Either add a *Run Script* build phase (before *Copy Bundle
  Resources*) that copies `ios/flavors/$FLAVOR/GoogleService-Info.plist` over
  the bundled one for the beta configuration, or rely only on the Dart options
  (`lib/firebase_options_beta.dart`) passed to `Firebase.initializeApp`.

## 3. Xcode capabilities

Open `ios/Runner.xcworkspace` → target **Runner** → **Signing & Capabilities**
(do it for **All** configurations: Debug / Release / Profile and each flavor):

1. **+ Capability → Push Notifications**. Xcode creates
   `ios/Runner/Runner.entitlements`:
   ```xml
   <key>aps-environment</key>
   <string>development</string>
   ```
   (`development` is fine; App Store / TestFlight builds are re-signed as
   `production` automatically.)
2. **+ Capability → Background Modes** → tick **Remote notifications**
   (tick *Background fetch* only if you add background refresh later). This
   writes to `Info.plist`:
   ```xml
   <key>UIBackgroundModes</key>
   <array>
       <string>remote-notification</string>
   </array>
   ```

## 4. AppDelegate.swift

Already in `ios/Runner/AppDelegate.swift`:

```swift
if #available(iOS 10.0, *) {
    UNUserNotificationCenter.current().delegate = self
}
```

This is required by `flutter_local_notifications` and lets `firebase_messaging`
show banners while the app is in the foreground.

Note: the AppDelegate also calls `requestAuthorization` +
`registerForRemoteNotifications` natively. The Dart side
(`FcmService._requestPermission`) already asks, so the native request is
redundant — keep only one if you want the permission prompt to appear at a
controlled moment.

Do **not** set `FirebaseAppDelegateProxyEnabled = NO` in `Info.plist` — the
plugin relies on method swizzling.

## 5. Podfile

```ruby
platform :ios, '15.0'
```

Then:

```bash
cd ios && pod install --repo-update && cd ..
```

## 6. Dart side

`setupFcmFromMainMethod()` (called after `Firebase.initializeApp`) runs
`FcmService.setup()`:

1. `requestPermission(alert, badge, sound)`
2. registers foreground / background / opened-app listeners
3. `setForegroundNotificationPresentationOptions(alert, badge, sound)` — iOS
   shows the banner natively in the foreground, no local push needed
4. gets the FCM token
5. `getInitialMessage()` for a tap that launched the app from terminated

On iOS the FCM token needs the APNs token first. Add this before
`getToken()` in `FcmService` (not done yet):

```dart
if (DeviceTools.isIOS()) {
  String? apns = await FirebaseMessaging.instance.getAPNSToken();
  for (var i = 0; apns == null && i < 5; i++) {
    await Future.delayed(const Duration(seconds: 1));
    apns = await FirebaseMessaging.instance.getAPNSToken();
  }
  if (apns == null) return; // no push on this device / simulator
}
final token = await FirebaseMessaging.instance.getToken();
```

## 7. How to test

1. Use a **real iPhone** (the simulator can receive pushes only on Apple-silicon
   Macs with iOS 16+, and not every case works there).
2. Run a debug build from Xcode or `flutter run --flavor <env>`; accept the
   permission prompt.
3. Copy the FCM token from the log (`fcm - FcmService ... token`).
4. Firebase Console → **Messaging** → *New campaign* → Notifications →
   **Send test message** → paste the token.
5. Test all four states: foreground, background, terminated (swipe the app
   away), and tap the banner in each — it must open the notifications screen.
6. To test the tap payload, add custom data keys: `user_id`, `user_panel`,
   `action`, `object_id`.

## 8. Troubleshooting

| Symptom | Check |
|---|---|
| `getToken()` throws `apns-token-not-set` | APNs token not ready → step 6 wait loop; Push capability missing (step 3) |
| Token received but nothing arrives | `.p8` not uploaded to **this** Firebase project (step 1); bundle id in `GoogleService-Info.plist` ≠ app bundle id |
| Works in debug, not in TestFlight | `.p8` key covers both; if you used old `.p12` certificates, upload the **production** one too |
| Nothing in background / terminated | `UIBackgroundModes` → `remote-notification` missing (step 3); payload must contain a `notification` block (data-only needs `content-available: 1`) |
| No banner while app is open | `setForegroundNotificationPresentationOptions` not called, or `UNUserNotificationCenter.delegate` not set |
| Tap does nothing | check logs `fcm - FcmNavigator.handleNotificationClick()`; `user_id` in payload must equal the logged-in user |
| Beta build gets prod pushes / none | beta `GoogleService-Info.plist` not bundled (step 2) |
| Permission prompt never shows | was denied before → Settings → app → Notifications, or delete and reinstall |
