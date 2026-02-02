# Firebase Configuration Update Required

**The previous Bundle ID `com.foodloop.app` was unavailable for signing (it's already taken by someone else).**

I have updated the app to use a unique ID:
**`com.foodloop.rakshan.live`**

## ⚠️ Action Required
You must update your Firebase Project to match this new ID.

1. Go to [Firebase Console](https://console.firebase.google.com/).
2. Select your `FoodLoop` project.
3. **Android App**:
   - Go to Project Settings > General > Your Apps > Android.
   - Click "Add App" (or update the existing one if possible, but adding new is safer).
   - Package Name: `com.foodloop.rakshan.live`
   - Download new `google-services.json` and replace the old one in `android/app/`.

4. **iOS App**:
   - Go to Project Settings > General > Your Apps > iOS.
   - Click "Add App".
   - Bundle ID: `com.foodloop.rakshan.live`
   - Download new `GoogleService-Info.plist` and replace the old one in `ios/Runner/`.
   
5. **Re-Add to Xcode** (Required again only if you deleted the old file reference, otherwise just overwriting the file on disk is usually enough, but verify in Xcode).

## Run Again
Once files are replaced:
```bash
flutter run
```
