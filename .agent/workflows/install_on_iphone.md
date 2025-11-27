---
description: How to install the app on iPhone for persistent use (without dev tools)
---

To install the app on your iPhone so it keeps running after you close your computer or stop the terminal, you need to install a **Release** or **Profile** build.

### Option 1: Direct Install (Easiest)

1.  Connect your iPhone to your Mac via USB.
2.  Unlock your iPhone and trust the computer if prompted.
3.  Run the following command in your terminal:

```bash
flutter run --release
```

4.  Once the app launches on your phone, you can stop the terminal command (Ctrl+C). The app will remain installed and functional.

> **Note:** If you are using a **Free Apple Developer Account**, this installation will expire after **7 days**, and you will need to reinstall it.

### Option 2: Create an IPA (For sharing or long-term)

If you have a paid Apple Developer Program membership, you can create an IPA file to share or upload to TestFlight.

1.  Open `ios/Runner.xcworkspace` in Xcode.
2.  Select your connected iPhone as the destination.
3.  Go to **Product > Archive**.
4.  Once archived, click **Distribute App** and choose **Ad Hoc** (for direct install) or **TestFlight**.

### Troubleshooting Signing Issues

If you see signing errors (e.g., "No profiles for 'com.example.fitstreak' were found"):

1.  Open `ios/Runner.xcworkspace` in Xcode.
2.  Click on the **Runner** project in the left navigator.
3.  Select the **Signing & Capabilities** tab.
4.  Ensure a **Team** is selected (Add an account if needed).
5.  Ensure a unique **Bundle Identifier** is set.
