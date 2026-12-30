# Preferences Tweak Template

Starter template for a tweak with a `SUBPROJECTS` PreferenceLoader settings bundle.

## Usage
1. Copy this directory to your workspace.
2. Update bundle IDs (`com.yourname.prefstweak`) in `control`, `Tweak.x`, `prefs/Resources/Info.plist`, and `prefs/Resources/Root.plist`.
3. Build with `make clean package THEOS_PACKAGE_SCHEME=rootless`.
