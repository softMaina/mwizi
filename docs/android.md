# Android builds

[Godot guide](godot.md) · [Export preset](../export_presets.cfg)

Use the same Godot version for the editor and export templates. This project was tested with 4.7.2.

1. Install the matching templates under **Editor → Manage Export Templates**.
2. Install the JDK and Android SDK components listed in [Godot’s Android export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html). In **Editor Settings → Export → Android**, set the Java SDK and Android SDK paths.
3. Open **Project → Export**, select the existing **Android** preset and resolve any missing-tool warnings. Keep debug signing enabled for a local test build.
4. Choose **Export Project** or run the commands below from the repository root.

```sh
mkdir -p build
godot --headless --import
godot --headless --export-debug Android build/Mwizi.apk
adb devices
adb install -r build/Mwizi.apk
```

The preset uses `ke.thikarush.runner` and includes ARMv7, ARM64 and x86_64. The game uses portrait orientation and local saves. It needs no internet permission.

If Android reports `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, the installed copy may use a different signing key. Use the original key to preserve the update path, or give your test build a distinct package name. Uninstalling can erase saved progress.

## Device check

- Start in airplane mode. Confirm the passenger marker and first voice line appear together.
- Swipe before leaving a car and check that the move executes as soon as the gap opens.
- Pause during a siren, switch apps, then resume. Check that traffic and speech resume once.
- Bank at the first junction. Relaunch and check the local leaderboard and mute preference.

For distribution, use your own release signing key. Keep credentials outside Git. The repository excludes local builds, keystores and Godot’s credential file.
