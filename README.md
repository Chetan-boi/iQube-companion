<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.png">
    <img src="assets/logo-light.png" alt="iQube Companion logo" width="140">
  </picture>
</p>

<h1 align="center">iQube Companion</h1>

<p align="center">
  Your TVS electric scooter's battery, charging status and range on your Mac desktop.
</p>

<p align="center">
  <img src="assets/hero.png" alt="iQube Companion widget in light and dark mode" width="820">
</p>

## About

iQube Companion is a macOS menu bar app with a desktop widget for TVS electric scooters, so you can check your scooter without reaching for your phone.

It shows:

- battery level, and each of the two batteries separately
- range for each riding mode
- time until full while charging, and a reminder to unplug
- whether it's parked, switched on, charging or asleep
- odometer, and when the last update came in

It works in light and dark mode. I tested it on a TVS Orbiter.

## Screenshots

The widget comes in three sizes:

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/sizes-dark.png">
  <img src="assets/sizes-light.png" alt="Small, Medium and Large widgets" width="820">
</picture>

While charging:

<img src="assets/charging.png" alt="Widget while charging, with time to full" width="560">

When the session has expired:

<img src="assets/signed-out.png" alt="Widget asking the user to sign in again" width="560">

## Install

You need macOS 14 or later, on Apple Silicon or Intel.

1. Download the DMG from the [latest release](../../releases/latest).
2. Open it and drag **iQube Companion** into **Applications**.
3. Open the app. macOS blocks it the first time because it isn't notarized by Apple. Click **Done**, then go to **System Settings > Privacy & Security** and click **Open Anyway**.

A scooter icon shows up in the menu bar. There is no Dock icon.

### No scooter? Try demo mode

1. Click the scooter icon in the menu bar, then **Settings…**
2. In the **Settings** tab, click **Try with sample data**.
3. The menu bar, dashboard and widget now show a demo scooter. Click **Exit demo** to stop.

## Connect your scooter

You need an Android phone with TVS Connect signed in, and a USB cable. It doesn't work with an iPhone.

1. On the phone, go to **Settings > About phone** and tap **Build number** seven times. Then turn on **USB debugging** in **Developer options**.
2. Connect the phone to your Mac and tap **Allow**.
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

A session lasts about three months. When the widget says **Session expired**, run the script again.

## Add the widget

Right-click your desktop, choose **Edit Widgets**, search for **iQube Companion** and drag the size you want onto the desktop.

The widget only updates while the app is running, so turn on **Launch at login** in Settings.

## How it works
The app requires a valid session from the TVS Connect app on your phone, there is a helper script in `scripts/get_token_session.sh`, it reads the session over `adb` and saves it in your Mac's Keychain.

When the app starts, it asks TVS for the last reading, so some data is available right away, then it opens a live connection, and while the scooter is awake it gets a new reading about every 5 seconds.

When the scooter has been parked for a while it goes to sleep and live connection goes quiet. The app then asks for the last reading every 10 minutes instead. 

The widget never goes online. The app writes each update to a file called `snapshot.json`, and the widget just reads that file.

Early versions kept asking for the Keychain password 8 times everytime you started the app. Now all four session values are saved as one Keychain item, so macOS only asks once now.

```mermaid
graph TD
    A["Scooter"] --> B["TVS servers"]
    B -->|"live, every 5 seconds"| C["Menu bar app"]
    B -->|"last reading, when it's asleep"| C
    C --> D["snapshot.json"]
    D --> E["Widget"]
```

## Privacy

Your session is saved in the macOS Keychain. The helper script uses a temporary file while it runs and deletes it at the end.

The app only talks to TVS (`tvsiqubeapi.tvsmotor.com` and `p360.tvsmotor.com`) and has no analytics. It doesn't save or show your scooter's location.

To remove everything, click **Sign out** in Settings, quit the app, then delete it and the folder `~/Library/Application Support/TVSConnectWidget`.

## If something doesn't work

- **`adb devices` shows nothing or "unauthorized":** unlock the phone and tap **Allow**. If it doesn't ask, try another cable, some only charge.
- **The widget shows old values:** your scooter is probably asleep. If it isn't, check that the app is running and click **Reconnect**.
- **macOS asks for Keychain access after an update:** click **Always Allow**.
- **The widget isn't in Edit Widgets:** open the app once, then look again.

## Disclaimer

This is an unofficial project and isn't connected to TVS Motor Company. "TVS", "iQube", "Orbiter" and "TVS Connect" are their trademarks.
