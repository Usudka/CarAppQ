# Guide to Open and Run CarAppQ in Android Studio

This guide will help you open and run the CarAppQ Flutter project in Android Studio.

## Prerequisites

1. **Android Studio** (latest version recommended)
2. **Flutter SDK** (properly installed and configured)
3. **Android SDK** (with API level 35 or higher)
4. **Java Development Kit (JDK)** 17 or higher

## Project Structure

The CarAppQ project follows the standard Flutter structure with Android-specific files in the `android` directory:

```
CarAppQ/
├── lib/                 # Flutter/Dart source code
├── android/             # Android native code and configuration
│   ├── app/             # App module
│   ├── build.gradle     # Project-level Gradle configuration
│   ├── build.gradle.kts # Project-level Gradle configuration (Kotlin DSL)
│   ├── settings.gradle.kts # Project settings
│   └── gradle/          # Gradle wrapper
├── ios/                 # iOS native code (not covered in this guide)
├── pubspec.yaml         # Flutter dependencies
└── ...
```

## Opening the Project in Android Studio

### Method 1: Open the Android Module Directly

1. Launch Android Studio
2. Select **File** → **Open**
3. Navigate to the `android` folder within your CarAppQ project directory
4. Select the `android` folder and click **OK**
5. Wait for Android Studio to sync the project

### Method 2: Open the Full Flutter Project

1. Launch Android Studio
2. Select **File** → **Open**
3. Navigate to the root folder of your CarAppQ project
4. Select the root folder and click **OK**
5. Android Studio should recognize this as a Flutter project

## Configuration Steps

### 1. Verify Flutter SDK Path

1. Go to **File** → **Settings** (Windows/Linux) or **Android Studio** → **Preferences** (macOS)
2. Navigate to **Languages & Frameworks** → **Flutter**
3. Ensure the **Flutter SDK path** is correctly set to your Flutter installation directory

### 2. Check Android SDK Path

1. Go to **File** → **Project Structure**
2. Under **SDK Location**, verify that the **Android SDK Location** is correct
3. Make sure you have API level 35 installed (required by this project)

### 3. Sync Project with Gradle Files

1. Click on **File** → **Sync Project with Gradle Files**
2. Or click the "Sync Now" banner that appears at the top of the editor
3. Wait for the sync to complete

## Running the Project

### Running on an Emulator

1. Create an Android Virtual Device (AVD):
   - Open **AVD Manager** from the toolbar
   - Click **Create Virtual Device**
   - Choose a device definition and Android version (API 30 or higher recommended)
   - Complete the AVD setup

2. Run the app:
   - Select the AVD from the device dropdown in the toolbar
   - Click the **Run** button (green play icon) or press **Shift+F10**

### Running on a Physical Device

1. Enable Developer Options and USB Debugging on your Android device
2. Connect your device to your computer via USB
3. Allow USB debugging when prompted on your device
4. Select your device from the device dropdown in the toolbar
5. Click the **Run** button or press **Shift+F10**

## Troubleshooting Common Issues

### Issue 1: "NDK not configured" or "NDK version mismatch"

**Solution:**
The project is already configured to use NDK version 27.0.12077973. If you still encounter issues:

1. Open the SDK Manager in Android Studio
2. Go to the **SDK Tools** tab
3. Check **NDK (Side by side)** and install version 27.0.12077973
4. Ensure your `android/app/build.gradle` has:
   ```gradle
   android {
       ndkVersion = "27.0.12077973"
   }
   ```

### Issue 2: Gradle sync failed

**Solution:**
1. Check your internet connection
2. Ensure you have the correct Gradle version (8.9 or higher)
3. Verify the distribution URL in `android/gradle/wrapper/gradle-wrapper.properties`:
   ```
   distributionUrl=https\://services.gradle.org/distributions/gradle-8.9-all.zip
   ```
4. Try **File** → **Invalidate Caches and Restart**

### Issue 3: Missing Flutter plugins

**Solution:**
1. Install the Flutter and Dart plugins in Android Studio:
   - Go to **File** → **Settings** → **Plugins**
   - Search for "Flutter" and install both Flutter and Dart plugins
   - Restart Android Studio

### Issue 4: Build fails with desugaring errors

**Solution:**
The project already includes the desugaring library. Ensure your `android/app/build.gradle` has:
```gradle
android {
    compileOptions {
        coreLibraryDesugaringEnabled = true
    }
}

dependencies {
    coreLibraryDesugaring "com.android.tools:desugar_jdk_libs:2.0.4"
}
```

## Project-Specific Configuration

### Database
The app uses SQLite via the sqflite plugin for local data storage.

### Permissions
The app requires the following permissions (already configured in `AndroidManifest.xml`):
- INTERNET
- WRITE_EXTERNAL_STORAGE
- READ_EXTERNAL_STORAGE
- WAKE_LOCK
- RECEIVE_BOOT_COMPLETED
- VIBRATE
- USE_FULL_SCREEN_INTENT
- POST_NOTIFICATIONS (for Android 13+)

### Dependencies
Key dependencies are managed through `pubspec.yaml`:
- provider: For state management
- sqflite: For database operations
- flutter_local_notifications: For notifications
- pdf, csv: For export functionality

## Building Release APK

To build a release APK:

1. Open Terminal in Android Studio
2. Navigate to the project root directory
3. Run:
   ```bash
   flutter build apk --release
   ```
4. The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`

## Additional Notes

1. The project supports both Kotlin and Java code (though primarily uses Kotlin)
2. The app namespace is `com.example.carappq`
3. Minimum SDK version is defined by Flutter (typically API 21)
4. Target SDK version is 35

For any issues not covered in this guide, please refer to the Flutter documentation or create an issue in the project repository.