# Android Export Setup Guide

## **Summary: Mobile Ready** ✅
Your game is now fully configured for Android with:
- ✅ Virtual joystick for movement (left side, drag to move)
- ✅ Large INTERACT button (right side, tap to interact)
- ✅ Quest and Menu buttons (top-right, small buttons)
- ✅ All controls hidden on PC, auto-enabled on Android
- ✅ Debug logs for verification on device

---

## **Step 1: Prepare Android SDK & JDK**

### **Option A: Using Android Studio (Recommended)**
1. Download and install **Android Studio** from https://developer.android.com/studio
2. During installation, it will auto-configure SDK, NDK, and command-line tools
3. Note the Android SDK location (usually `C:\Users\<YourName>\AppData\Local\Android\Sdk`)

### **Option B: Command-line Setup**
If you prefer manual setup:
```bash
# Install Android SDK Command-line Tools from https://developer.android.com/studio
# Set ANDROID_HOME environment variable:
# - Right-click This PC → Properties → Advanced system settings → Environment Variables
# - Create new variable: ANDROID_HOME = C:\Users\<YourName>\AppData\Local\Android\Sdk
```

### **Install Java JDK 17 (Required)**
1. Download from https://adoptium.net/ (OpenJDK 17+)
2. Install to default location (or note the path)
3. Godot will detect it automatically or you can specify in Editor Settings

---

## **Step 2: Configure Godot Export Settings**

1. **Open Godot Editor**
2. Go to **Editor → Editor Settings** (top menu)
3. Search for "Android" in the settings search bar
4. Configure these keys:

```
Android → ADB: <path_to_adb.exe>
  Example: C:/Users/<YourName>/AppData/Local/Android/Sdk/platform-tools/adb.exe

Android → NDK: <path_to_ndk>
  Example: C:/Users/<YourName>/AppData/Local/Android/Sdk/ndk/25.1.8937393 (or latest)

Android → SDK: <path_to_sdk>
  Example: C:/Users/<YourName>/AppData/Local/Android/Sdk

Android → Java: <path_to_java.exe>
  Example: C:/Program Files/Eclipse Adoptium/jdk-17.0.11.9-hotspot/bin/java.exe
```

### **Find Exact Paths (Windows)**
```powershell
# Open PowerShell and run:
Get-ChildItem "C:\Users\$env:USERNAME\AppData\Local\Android\Sdk\platform-tools" -Filter adb.exe
Get-ChildItem "C:\Program Files\Eclipse Adoptium" -Filter java.exe -Recurse
```

---

## **Step 3: Create Android Export Preset**

1. Go to **Project → Export** (top menu)
2. Click **"Add Preset"** button (or the + icon)
3. Select **"Android"** from the list
4. Configure the preset:

| Setting | Value | Notes |
|---------|-------|-------|
| **Unique Name** | `com.yourname.schedulerslabyrinth` | Must be unique (reverse domain format) |
| **Package Name** | Same as above | Auto-filled |
| **Version Code** | `1` | Increment for each release (2, 3, etc.) |
| **Version Name** | `1.0.0` | Human-readable version |
| **Min SDK** | `21` | Android 5.0+ support |
| **Target SDK** | `34` | Latest Android version |

5. **Keystore Setup** (for debug builds, you can skip signing):
   - For **Debug APK**: Leave blank (Godot auto-signs with debug key)
   - For **Release APK**: Create a keystore (see Step 4 below)

6. Click **"Export Project"** to save preset

---

## **Step 4: Create Release Keystore (Optional, for Play Store)**

If you plan to upload to Google Play Store later:

```bash
# Open Command Prompt and run:
keytool -genkeypair -v -keystore my-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mygamekey
```

**Prompts:**
- Keystore password: `<choose a password>`
- Key password: `<same password>`
- Name (CN): `Your Name`
- Organization (O): `Your Company` (or leave blank)
- City (L): `Your City` (or leave blank)
- State (ST): `Your State` (or leave blank)
- Country (C): `US` (2-letter code)

**Save the keystore file** (e.g., `my-release-key.jks`) in your project folder.

In Godot export preset, add:
- **Keystore Path**: `res://my-release-key.jks`
- **Keystore Password**: `<your password>`
- **Key Alias**: `mygamekey`
- **Key Password**: `<your password>`

---

## **Step 5: Export APK**

### **Via Godot Editor**
1. Go to **Project → Export**
2. Select the **"Android"** preset you created
3. Click **"Export Project"** (or "Export APK" button)
4. Choose a save location (e.g., `builds/schedulers_labyrinth_debug.apk`)
5. Click **"Save"**

### **Via Command Line**
```bash
# Debug APK (unsigned, faster)
godot --export-debug "Android" builds/schedulers_labyrinth_debug.apk

# Release APK (requires keystore configured in preset)
godot --export "Android" builds/schedulers_labyrinth_release.apk
```

---

## **Step 6: Install & Test on Android Device**

```bash
# Connect Android device via USB (enable USB debugging in developer settings)

# Verify device is connected
adb devices

# Install APK
adb install -r builds/schedulers_labyrinth_debug.apk

# Launch the app
adb shell am start -n com.yourname.schedulerslabyrinth/com.yourname.schedulerslabyrinth.MainActivity

# Watch console logs in real-time
adb logcat -s godot | grep -E "TouchControls|Joystick|Interact|Quest|Menu"
```

---

## **Step 7: Verify Mobile Controls Work**

On your Android device:

| Control | Expected Behavior |
|---------|-------------------|
| **Left Joystick** | Drag circle; player moves in that direction |
| **Right INTERACT Button** | Tap to advance dialogue, submit answers in battle |
| **Top-right QUEST Button** | Tap to toggle quest panel |
| **Top-right MENU Button** | Tap to pause game |

**Check Logcat output for:**
```
Joystick: Touch started at...
Joystick: UP, LEFT, DOWN, RIGHT
Joystick: Released...
TouchControls: Interact button pressed
TouchControls: Quest button pressed
TouchControls: Menu button pressed
```

---

## **Troubleshooting**

| Issue | Solution |
|-------|----------|
| **"Android SDK not found"** | Set correct path in Editor Settings → Android → SDK |
| **"JDK not found"** | Install OpenJDK 17 from adoptium.net, set path in Editor Settings |
| **"adb not found"** | Ensure SDK path is correct; adb should be at `<SDK>/platform-tools/adb.exe` |
| **App crashes on startup** | Check logcat: `adb logcat -s godot` for error messages |
| **Touch buttons don't appear** | On Android, they should auto-enable. If not, check `touch_controls.gd` visibility flag. |
| **Joystick doesn't move player** | Verify "up", "down", "left", "right" actions exist in Project → Project Settings → Input Map |
| **Button presses don't work** | Ensure SceneManager is loaded (it's an autoload, should be in Project → Project Settings → Autoload) |

---

## **Next Steps**

1. ✅ Install Android Studio or SDK command-line tools
2. ✅ Configure Godot Editor Settings with SDK/JDK paths
3. ✅ Create Android export preset (copy values above)
4. ✅ Export APK (debug first, no signing needed)
5. ✅ Install on Android device via `adb install -r`
6. ✅ Test all touch controls on device
7. ✅ If uploading to Play Store: create release keystore, sign APK, follow Play Store submission

---

## **File Locations (Windows)**

```
Godot: C:\Program Files\Godot\godot.exe
Android SDK: C:\Users\<YourName>\AppData\Local\Android\Sdk
JDK: C:\Program Files\Eclipse Adoptium\jdk-17.x.x (or similar)
ADB: C:\Users\<YourName>\AppData\Local\Android\Sdk\platform-tools\adb.exe
```

---

**Your game is ready for Android! Follow the steps above to export and test. Let me know if you hit any issues.** 🎮📱
