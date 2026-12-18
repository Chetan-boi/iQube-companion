## Install

Download the DMG from the [latest release](../../releases/latest) and install it by dragging app into applications.

> MacOS blocks it the first time because it isn't notarized by Apple. Click **Done**, then go to **System Settings > Privacy & Security** and click **Open Anyway**.

A scooter icon shows up in the menu bar. There is no Dock icon.

Log in into the app from `Settings > Log in with OTP`

The dashboard and widget start showing your scooter. A session lasts about three months. When the widget says **Session expired**, log in again.

### Other way: from your Android phone

you can also copy the session from the TVS Connect app instead. You need an Android phone with TVS Connect signed in, and a USB cable.

1. On the phone, go to **Settings > About phone** and tap **Build number** seven times. Then turn on **USB debugging** in **Developer options**.
2. Connect the phone to your Mac via USB and tap **Allow**.
3. Install `adb`:

   ```bash
   brew install android-platform-tools
   ```

4. Run the helper script and keep the phone unlocked until it's done:

   ```bash
   curl -O https://raw.githubusercontent.com/Chetan-boi/iQube-companion/main/scripts/get_token_session.sh
   zsh get_token_session.sh
   ```

The script restarts TVS Connect on your phone, reads your session and saves it in the Keychain. You can turn USB debugging off afterwards.

To paste the values into Settings yourself, run `zsh get_token_session.sh --print`. Don't share them with anyone, because they give access to your scooter's data and location.

When the widget says **Session expired**, log in with OTP or run the script again.

## Add the widget

Right-click your desktop, choose **Edit Widgets**, search for **iQube Companion** and drag the size you want onto the desktop.

The widget only updates while the app is running, so turn on **Launch at login** in Settings.
