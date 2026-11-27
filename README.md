# Aetheria

Meta Quest OpenXR game for Godot 4.8-beta5: procedural sky atmosphere, a 4 km x 4 km plain, and thumbstick locomotion.

- Left thumbstick: smooth movement (relative to head direction)
- Right thumbstick: 45 degree snap turn

## Status

Validated with Godot 4.8-beta5 (headless): project imports and the main scene runs with no script/scene errors.
NOT tested on a headset, and the APK has not been built (see below).

## Build the APK (on your own machine)

1. Install Godot 4.8-beta5 and its export templates (Editor > Manage Export Templates).
2. Install JDK 17, Android Studio (or command-line SDK with build-tools + platform for API 34), and set the paths in Editor Settings > Export > Android.
3. Install the **Godot OpenXR Vendors** plugin (AssetLib, or github.com/GodotVR/godot_openxr_vendors) and enable it in Project Settings > Plugins.
4. Project > Install Android Build Template.
5. Project > Export > "Meta Quest" preset: confirm "Use Gradle Build" is on, XR Mode = OpenXR, and enable the Meta plugin under Plugins.
6. Export Project (or Export APK) to `build/Aetheria.apk`, then `adb install -r build/Aetheria.apk` with the Quest in developer mode.
