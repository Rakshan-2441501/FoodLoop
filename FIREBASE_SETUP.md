# Firebase Configuration Setup Guide

To enable real-world authentication (Google Sign-In, Email/Password), you must link this app to your Firebase Project.

## Step 1: Create a Firebase Project
1. Go to [console.firebase.google.com](https://console.firebase.google.com/).
2. Click **Add Project** and name it `FoodLoop`.
3. Enable **Google Analytics** (optional).

## Step 2: Enable Authentication
1. In your Firebase Console, go to **Build > Authentication**.
2. Click **Get Started**.
3. Enable **Email/Password** provider.
4. Enable **Google** provider.
5. (Optional) Enable **Apple** provider.

## Step 3: Add Android Config
1. In Project Overview, click the **Android** icon.
2. Enter the package name: `com.foodloop.app` (or check `android/app/build.gradle` for `applicationId`).
3. Click **Register App**.
4. Download **google-services.json**.
5. Move this file to: `android/app/google-services.json`.

## Step 4: Add iOS Config
1. In Project Overview, click the **iOS** icon.
2. Enter the Bundle ID: `com.foodloop.app` (or check Xcode).
3. Click **Register App**.
4. Download **GoogleService-Info.plist**.
5. Move this file to: `ios/Runner/GoogleService-Info.plist`.
   - **Important**: You must also add this file to the project via Xcode (Runner > Add Files to Runner).

## Step 5: Run the App
Now that the credentials are in place, run the app:
```bash
flutter run
```

> **Note**: If `flutter run` fails with "configuration not found", ensure those files are in the exact locations specified above.
