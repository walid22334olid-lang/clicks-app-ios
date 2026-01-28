# CLICKS App - Complete Setup & Deployment Guide

This comprehensive guide walks you through setting up, configuring, and deploying the CLICKS messaging app on both Replit and local development environments.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Firebase Configuration](#firebase-configuration)
3. [Replit Setup](#replit-setup)
4. [Local Development Setup](#local-development-setup)
5. [Building for Production](#building-for-production)
6. [Troubleshooting](#troubleshooting)

---

## Prerequisites

Before starting, ensure you have the following:

| Requirement | Purpose | Link |
|-------------|---------|------|
| **Google Account** | For Firebase Console access | [Create Account](https://accounts.google.com/signup) |
| **Replit Account** | For online development | [Sign Up](https://replit.com/signup) |
| **Flutter SDK** | For local development | [Install Flutter](https://flutter.dev/docs/get-started/install) |
| **Android Studio** | For Android builds | [Download](https://developer.android.com/studio) |
| **Xcode** | For iOS builds (macOS only) | [Download](https://developer.apple.com/xcode/) |

---

## Firebase Configuration

Firebase provides the backend infrastructure for CLICKS. Follow these steps to set up your Firebase project.

### Step 1: Create Firebase Project

1. Navigate to the [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** or **"Create a project"**
3. Enter project name: `clicks-app` (or your preferred name)
4. Disable Google Analytics (optional for development)
5. Click **"Create project"** and wait for initialization

### Step 2: Register Apps

#### Android App Registration

1. In your Firebase project dashboard, click the **Android icon** to add an Android app
2. Enter the following details:
   - **Android package name:** `com.clicks.app`
   - **App nickname:** `CLICKS Android` (optional)
   - **Debug signing certificate SHA-1:** (optional for development)
3. Click **"Register app"**
4. Download the `google-services.json` file
5. Place this file in: `clicks_app/android/app/google-services.json`

#### iOS App Registration

1. In your Firebase project dashboard, click the **iOS icon** to add an iOS app
2. Enter the following details:
   - **iOS bundle ID:** `com.clicks.app`
   - **App nickname:** `CLICKS iOS` (optional)
   - **App Store ID:** (leave empty for now)
3. Click **"Register app"**
4. Download the `GoogleService-Info.plist` file
5. Place this file in: `clicks_app/ios/Runner/GoogleService-Info.plist`

### Step 3: Enable Firebase Services

#### Authentication (Phone Sign-In)

1. In Firebase Console, go to **Build → Authentication**
2. Click **"Get started"**
3. Go to the **"Sign-in method"** tab
4. Enable **"Phone"** provider
5. Click **"Save"**

**Important:** For production, you need to configure your app's SHA-1 certificate fingerprint and enable App Check to prevent abuse.

#### Firestore Database

1. In Firebase Console, go to **Build → Firestore Database**
2. Click **"Create database"**
3. Select **"Start in test mode"** (for development)
4. Choose your preferred Cloud Firestore location
5. Click **"Enable"**

**Security Rules (for production):**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Chats collection
    match /chats/{chatId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participants;
      
      match /messages/{messageId} {
        allow read, write: if request.auth != null && 
          request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participants;
      }
    }
    
    // Groups collection
    match /groups/{groupId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participants;
    }
    
    // Channels collection
    match /channels/{channelId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.auth.uid == resource.data.channelOwnerId;
    }
    
    // Stories collection
    match /stories/{storyId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
    
    // Calls collection
    match /calls/{callId} {
      allow read, write: if request.auth != null && 
        (request.auth.uid == resource.data.callerId || 
         request.auth.uid == resource.data.receiverId);
    }
  }
}
```

#### Firebase Storage

1. In Firebase Console, go to **Build → Storage**
2. Click **"Get started"**
3. Select **"Start in test mode"** (for development)
4. Choose your preferred storage location
5. Click **"Done"**

**Security Rules (for production):**

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /profile_pictures/{userId}/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /chat_media/{chatId}/{fileName} {
      allow read, write: if request.auth != null;
    }
    
    match /voice_messages/{chatId}/{fileName} {
      allow read, write: if request.auth != null;
    }
    
    match /stories/{userId}/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /group_icons/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    match /channel_icons/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

#### Cloud Messaging (FCM)

1. In Firebase Console, go to **Build → Cloud Messaging**
2. No additional setup required for basic functionality
3. For iOS, you'll need to upload your APNs authentication key (see iOS setup below)

### Step 4: Update Firebase Configuration in Code

Open `lib/config/firebase_options.dart` and replace the placeholder values with your actual Firebase project credentials.

**To find your credentials:**

1. In Firebase Console, go to **Project Settings** (gear icon)
2. Scroll down to **"Your apps"** section
3. Select your Android or iOS app
4. Copy the configuration values

**Example configuration:**

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'AIzaSyC1234567890abcdefghijklmnopqrstu',
  appId: '1:123456789012:android:abcdef1234567890',
  messagingSenderId: '123456789012',
  projectId: 'clicks-app-12345',
  storageBucket: 'clicks-app-12345.appspot.com',
);
```

---

## Replit Setup

Replit provides a browser-based development environment. While it cannot build native mobile apps directly, it's excellent for development and testing using Flutter Web.

### Step 1: Create Replit Project

1. Go to [Replit](https://replit.com/)
2. Click **"Create Repl"**
3. Search for and select **"Flutter"** template
4. Name your Repl: `clicks-app`
5. Click **"Create Repl"**

### Step 2: Upload Project Files

1. In your Replit workspace, delete the default files
2. Upload the entire `clicks_app` folder contents to the root of your Repl
3. Ensure the folder structure matches the original project

### Step 3: Install Dependencies

1. Open the **Shell** tab in Replit
2. Run the following command:

```bash
flutter pub get
```

This will download all the packages specified in `pubspec.yaml`.

### Step 4: Run the App

1. In the **Shell** tab, run:

```bash
flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0
```

2. Replit will display a preview window with your app running in web mode
3. You can interact with the app directly in the browser

### Limitations on Replit

- **No native builds:** Replit cannot compile APK or IPA files
- **Web mode only:** Some features (like WebRTC calls) may have limited functionality in web mode
- **Performance:** Web preview may be slower than native apps

**Recommendation:** Use Replit for rapid prototyping and code editing, then export the project to build native apps locally.

---

## Local Development Setup

For full native app development and testing, set up Flutter on your local machine.

### Step 1: Install Flutter SDK

#### Windows

1. Download Flutter SDK from [flutter.dev](https://flutter.dev/docs/get-started/install/windows)
2. Extract the zip file to a location (e.g., `C:\src\flutter`)
3. Add Flutter to your PATH:
   - Search for "Environment Variables" in Windows
   - Edit the `Path` variable and add `C:\src\flutter\bin`
4. Run `flutter doctor` in Command Prompt to verify installation

#### macOS

1. Download Flutter SDK from [flutter.dev](https://flutter.dev/docs/get-started/install/macos)
2. Extract the zip file to a location (e.g., `~/development/flutter`)
3. Add Flutter to your PATH by editing `~/.zshrc` or `~/.bash_profile`:
   ```bash
   export PATH="$PATH:$HOME/development/flutter/bin"
   ```
4. Run `flutter doctor` in Terminal to verify installation

#### Linux

1. Download Flutter SDK from [flutter.dev](https://flutter.dev/docs/get-started/install/linux)
2. Extract the tar file to a location (e.g., `~/development/flutter`)
3. Add Flutter to your PATH by editing `~/.bashrc`:
   ```bash
   export PATH="$PATH:$HOME/development/flutter/bin"
   ```
4. Run `flutter doctor` in Terminal to verify installation

### Step 2: Install Android Studio (for Android)

1. Download and install [Android Studio](https://developer.android.com/studio)
2. Open Android Studio and go to **Preferences → Plugins**
3. Install the **Flutter** and **Dart** plugins
4. Restart Android Studio
5. Run `flutter doctor` and accept Android licenses if prompted:
   ```bash
   flutter doctor --android-licenses
   ```

### Step 3: Install Xcode (for iOS - macOS only)

1. Install Xcode from the [Mac App Store](https://apps.apple.com/us/app/xcode/id497799835)
2. Open Xcode and accept the license agreement
3. Install additional components when prompted
4. Install CocoaPods:
   ```bash
   sudo gem install cocoapods
   ```
5. Run `flutter doctor` to verify Xcode setup

### Step 4: Clone and Run the Project

1. Clone the project repository:
   ```bash
   git clone <your-repo-url>
   cd clicks_app
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app on an emulator or connected device:
   ```bash
   flutter run
   ```

4. To select a specific device:
   ```bash
   flutter devices  # List available devices
   flutter run -d <device-id>
   ```

---

## Building for Production

### Android APK Build

1. **Build debug APK:**
   ```bash
   flutter build apk --debug
   ```
   Output: `build/app/outputs/flutter-apk/app-debug.apk`

2. **Build release APK:**
   ```bash
   flutter build apk --release
   ```
   Output: `build/app/outputs/flutter-apk/app-release.apk`

3. **Build App Bundle (for Google Play Store):**
   ```bash
   flutter build appbundle --release
   ```
   Output: `build/app/outputs/bundle/release/app-release.aab`

### iOS IPA Build (macOS only)

1. **Open in Xcode:**
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Configure signing:**
   - Select the `Runner` project in Xcode
   - Go to **Signing & Capabilities**
   - Select your development team
   - Ensure the bundle identifier is `com.clicks.app`

3. **Build release IPA:**
   ```bash
   flutter build ios --release
   ```

4. **Archive for App Store:**
   - In Xcode, select **Product → Archive**
   - Once archived, click **Distribute App**
   - Follow the prompts to upload to App Store Connect

---

## Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| **Firebase initialization error** | Verify `google-services.json` and `GoogleService-Info.plist` are in the correct locations |
| **Phone authentication not working** | Ensure Phone sign-in is enabled in Firebase Console and SHA-1 is configured for Android |
| **Build errors on iOS** | Run `cd ios && pod install` to update CocoaPods dependencies |
| **Encryption errors** | Ensure `flutter_secure_storage` permissions are set in AndroidManifest.xml and Info.plist |
| **WebRTC calls not connecting** | Check that STUN/TURN servers are accessible and Firestore security rules allow call documents |

### Getting Help

- **Flutter Documentation:** [flutter.dev/docs](https://flutter.dev/docs)
- **Firebase Documentation:** [firebase.google.com/docs](https://firebase.google.com/docs)
- **Stack Overflow:** Search for specific error messages
- **GitHub Issues:** Report bugs in the project repository

---

## Next Steps

1. **Customize branding:** Replace logo and colors in `lib/config/app_theme.dart`
2. **Add more features:** Extend the app with additional functionality
3. **Implement analytics:** Add Firebase Analytics for user insights
4. **Set up CI/CD:** Automate builds using GitHub Actions or Codemagic
5. **Publish to stores:** Submit to Google Play Store and Apple App Store

---

**Developed by a Senior Full-Stack Mobile Developer**

This project demonstrates production-ready architecture for a modern messaging app using Flutter, Firebase, and end-to-end encryption principles.
