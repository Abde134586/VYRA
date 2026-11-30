# VYRA — Virtual Yield & Response Assistant
**FARVEX product · Arabic-first Flutter mobile prototype**

## Current prototype features
- Arabic RTL dark interface and bottom navigation
- Dashboard overview
- Product catalog (add/remove; local device persistence)
- AI persona settings (language, tone, emojis, demo auto-reply toggle, instructions)
- Store details and FAQ/knowledge entries saved locally

## Important prototype limits
This build is **not connected to Instagram or a real AI model**. The auto-reply toggle is only a local demo setting. The inbox is a placeholder. Data is saved on the device only. No cloud backend, multi-user login, subscription payments, redemption codes, owner dashboard, Meta OAuth/webhooks, or production security are included yet.

## Build locally (if Flutter is installed)
```sh
flutter pub get
flutter run
flutter build apk --release
```

## Build an APK with GitHub Actions
1. Upload the contents of this folder to a GitHub repository (including the hidden `.github` folder).
2. Open the repository's **Actions** tab and select **Build VYRA Android APK**.
3. Click **Run workflow** (or wait for a push-triggered run).
4. When the run succeeds, open it and download the **VYRA-Android-APK** artifact.

The workflow generates the Android project scaffold in the cloud, then builds the APK. Package ID: `com.farvex.vyra`.
