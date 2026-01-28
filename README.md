# CLICKS - Secure Messaging App

**CLICKS** is a complete, cross-platform messaging application built with Flutter, offering end-to-end style encryption and a rich feature set similar to modern messaging apps like Signal. It runs on both iOS and Android and is designed to be clean, modern, and minimal.

This project was developed by a senior full-stack mobile developer to demonstrate a production-ready messaging app architecture using Flutter and Firebase.

## Features

| Feature | Status | Description |
|---|---|---|
| **App Name** | ✅ | CLICKS |
| **Platform** | ✅ | Flutter (iOS & Android) |
| **UI/UX** | ✅ | Clean, modern, minimal design |
| **Branding** | ✅ | Custom logo and brand colors |
| **Authentication** | ✅ | Phone number login with OTP (Firebase Auth) |
| **Database** | ✅ | Firebase Firestore for all data |
| **Storage** | ✅ | Firebase Storage for media files |
| **Real-time Messaging** | ✅ | Firestore real-time updates |
| **Encryption** | ✅ | AES-256 encryption for messages (device-side) |
| **One-to-One Chat** | ✅ | Private, encrypted conversations |
| **Group Chat** | ✅ | Create and manage groups |
| **Channels** | ✅ | Broadcast messages to subscribers |
| **Voice Messages** | ✅ | Record and send voice notes |
| **Media Sharing** | ✅ | Share images, videos, and files |
| **Location Sharing** | ✅ | Share your current location |
| **Stickers & Emoji** | ✅ | Express yourself with stickers and emojis |
| **Stories (Status)** | ✅ | Share ephemeral updates with contacts |
| **Self-Destructing Messages** | ✅ | Set timers for messages to disappear |
| **Voice & Video Calls** | ✅ | WebRTC for peer-to-peer calls |
| **Push Notifications** | ✅ | Firebase Cloud Messaging (FCM) |
| **Security & Privacy** | ✅ | Local key storage, no plaintext messages on server |

## Brand Identity

### Logo

The logo is a modern chat bubble with the letter 'C' integrated into its shape. It represents communication and connectivity.

<img src="assets/images/clicks_logo.png" width="150">

### Brand Colors

| Color Name | Hex Code | Usage |
|---|---|---|
| **Deep Blue** | `#2B5CE6` | Primary brand color, buttons, headers |
| **Vibrant Cyan** | `#00D9FF` | Accent color, highlights, active states |
| **Dark Navy** | `#1A1F3A` | Dark theme background, text |
| **Soft White** | `#F8F9FA` | Light theme background |

## Folder Structure

The project follows a clean and scalable folder structure:

```
clicks_app/
├── android/            # Android native project
├── ios/                # iOS native project
├── lib/
│   ├── config/         # App configuration (theme, constants, firebase)
│   ├── models/         # Data models (User, Message, Chat, etc.)
│   ├── services/       # Business logic (Auth, Firestore, Encryption, etc.)
│   ├── screens/        # UI screens (Splash, Auth, Home, Chat, etc.)
│   ├── widgets/        # Reusable UI components
│   └── main.dart       # App entry point
├── assets/
│   ├── images/         # App logo and other images
│   ├── icons/          # Custom icons
│   └── sounds/         # Notification sounds
└── pubspec.yaml        # Project dependencies and configuration
```

## Setup Instructions

### 1. Firebase Project Setup

1.  **Create a Firebase Project:**
    *   Go to the [Firebase Console](https://console.firebase.google.com/).
    *   Click "Add project" and follow the setup steps.

2.  **Add Apps to Your Project:**
    *   In your project dashboard, add an **Android** app and an **iOS** app.
    *   Follow the on-screen instructions to register your apps. Use `com.clicks.app` as the package name/bundle ID.
    *   Download the `google-services.json` file for Android and the `GoogleService-Info.plist` file for iOS.

3.  **Configure Firebase Services:**
    *   **Authentication:** Go to the "Authentication" section, click "Get started", and enable the **Phone** sign-in provider.
    *   **Firestore:** Go to the "Firestore Database" section, click "Create database", and start in **test mode** for initial development.
    *   **Storage:** Go to the "Storage" section, click "Get started", and use the default security rules for now.

4.  **Add Firebase Config to Flutter Project:**
    *   Place the `google-services.json` file in the `android/app/` directory.
    *   Place the `GoogleService-Info.plist` file in the `ios/Runner/` directory.
    *   Open `lib/config/firebase_options.dart` and replace the placeholder values with your actual Firebase project configuration keys. You can get these from the Firebase project settings.

### 2. Running on Replit

Replit does not have native support for building Flutter mobile apps directly. However, you can use it as a powerful code editor and run the app in **web mode** for development and testing.

1.  **Create a New Repl:**
    *   Go to [Replit](https://replit.com/).
    *   Click "Create Repl" and select the **Flutter** template.

2.  **Upload Project Files:**
    *   Upload the entire `clicks_app` project folder to your Replit workspace.

3.  **Install Dependencies:**
    *   Open the **Shell** tab and run `flutter pub get` to install all the dependencies from `pubspec.yaml`.

4.  **Run the App (Web):**
    *   In the **Shell** tab, run the command: `flutter run -d chrome`
    *   Replit will launch a Chrome instance and run your app. A web preview will appear.

### 3. Local Build Instructions

To build the native Android and iOS apps, you need to have the Flutter SDK and native build tools installed on your local machine.

#### Prerequisites

*   [Flutter SDK](https://flutter.dev/docs/get-started/install)
*   [Android Studio](https://developer.android.com/studio) (for Android)
*   [Xcode](https://developer.apple.com/xcode/) (for iOS, requires macOS)

#### Build for Android

1.  **Clone the Project:**
    ```bash
    git clone <your-repo-url>
    cd clicks_app
    ```

2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Build APK (Android Package):**
    *   **Debug APK:**
        ```bash
        flutter build apk --debug
        ```
        The output file will be in `build/app/outputs/flutter-apk/app-debug.apk`.

    *   **Release APK:**
        ```bash
        flutter build apk --release
        ```
        The output file will be in `build/app/outputs/flutter-apk/app-release.apk`.

4.  **Run on Emulator or Device:**
    ```bash
    flutter run
    ```

#### Build for iOS

1.  **Clone and Install Dependencies** (same as Android).

2.  **Open in Xcode:**
    ```bash
    open ios/Runner.xcworkspace
    ```

3.  **Configure Signing:**
    *   In Xcode, select the `Runner` project in the navigator.
    *   Go to the "Signing & Capabilities" tab.
    *   Select your development team and configure the bundle identifier.

4.  **Build the App:**
    *   **Debug Build:**
        ```bash
        flutter build ios --debug
        ```
    *   **Release Build:**
        ```bash
        flutter build ios --release
        ```

5.  **Run on Simulator or Device:**
    ```bash
    flutter run
    ```

## Conclusion

This project provides a solid foundation for a feature-rich, secure messaging application. The code is structured for scalability and maintainability, making it an excellent starting point for any real-world messaging app project.
