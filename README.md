<p align="center"><img src="docs/hero-en.webp" alt="Mimolid: Mac mini-style mode for your MacBook. Lid closed, no screen, still on your network."></p>
<h1 align="center">Mimolid</h1>
<p align="center">Mac mini-style mode for your MacBook: lid closed, no screen, still reachable on your network.</p>
<p align="center"><a href="https://github.com/rootofarch/Mimolid/releases/latest/download/Mimolid-arm64.zip"><b>Download for Apple silicon</b></a> · <a href="https://github.com/rootofarch/Mimolid/releases/latest/download/Mimolid.zip">Intel or universal</a> · <a href="https://rootofarch.github.io/Mimolid/">Website</a> · <a href="README.tr.md">Türkçe</a></p>

## What it does

Close a MacBook's lid and it goes to sleep, which stops whatever was running. With Mimolid on, it keeps working with the lid closed. By default this only happens on the charger. Use it for long builds, AI agents, downloads, or as a headless home server.

The name comes from **mi**ni **mo**de with the **lid** closed.

The mode only runs when you turn it on. When it is off, your Mac sleeps as usual, so closing the lid does not drain the battery.

## Use

The app lives in the menu bar.

<p align="center"><img src="docs/menu-en.webp" width="330" alt="The Mimolid menu with durations from 1 to 30 days"></p>

<p align="center"><sub>The menu images on this page are illustrations drawn from the app's own text. The real menus use the macOS look.</sub></p>

| Action | Result |
| --- | --- |
| Right-click | Turns on with no time limit, or turns off |
| Left-click | Opens the menu: 1, 2, 3, 5, 7, 14 or 30 days, another duration, or no time limit |

The text beside the icon shows the time left: `3d` is three days, `5h` is five hours and `∞` is no time limit. With **Show Temperature in Menu Bar** on, the chip temperature follows it.

The mode turns itself off when:

- the time you chose runs out
- the Mac has been off the charger for more than a minute (with **Only While Charging** on)
- the battery reaches your cutoff (with **Only While Charging** off)

If the lid is closed at that point and no external display is connected, the Mac goes to sleep.

## Settings

<p align="center"><img src="docs/settings-en.webp" width="700" alt="The Settings submenu with charging, battery and heat options"></p>

| Setting | What it does | Default |
| --- | --- | --- |
| Only While Charging | Turns the mode off when the charger is unplugged. Turn it off to run on battery too. | On |
| Low-Battery Cutoff | When running on battery, turns the mode off at 5, 10, 20, 30 or 50%. | 20% |
| Pause When Running Hot | Lets the Mac sleep when macOS reports high or critical heat. | Critical heat only |
| Show Temperature in Menu Bar | Shows the chip temperature next to the icon, also while the mode is off. The menu always shows it. | Off |

About the heat pause: high heat has to last a minute, critical heat pauses at once. If the lid is closed, the Mac goes to sleep and usually stays asleep until you open it. The mode resumes once the Mac is awake and has cooled down. Heavy work can reach high heat in normal use, so choose **At high heat** only if you accept interruptions.

About the temperature: it is the average of the chip's own sensors, updated every 15 seconds, and reading it needs no administrator rights. macOS has no public API for these sensors, so a macOS update can break it. If the sensors cannot be read, as on Intel Macs, the temperature is hidden. The heat pause does not depend on it.

## Reach it from other devices

<p align="center"><img src="docs/access-en.webp" width="600" alt="The Access from Other Devices submenu with SSH, Screen Sharing and File Sharing"></p>

While the mode is on, the Mac stays fully awake, so anything it already shares keeps answering on your local network with the lid closed:

- **Remote Login (SSH)**, from any computer
- **Screen Sharing**, from another Mac or any VNC client
- **File Sharing**, from Macs, iPhones, iPads and PCs
- **Your own services**, such as web servers, n8n or model servers, as long as they listen on the network and not only on `localhost`

Open **Access from Other Devices** in the menu. Click **Remote Login (SSH)**, **Screen Sharing** or **File Sharing** to open its section in System Settings, where you can turn it on or off and choose who has access. Below them you can copy the matching address, such as `ssh you@your-mac.local`. An address only works while its service is on.

What the app does not do:

- It never turns sharing on for you. You choose what to share in System Settings > General > Sharing.
- It does not open your Mac to the internet. To connect from outside your home, use a VPN such as Tailscale.
- It cannot help if the Mac loses Wi-Fi, the network blocks devices from seeing each other, or the firewall blocks the service.
- After a restart, log in once on the Mac so that your apps and Mimolid start again.

## Optional: use its screen from another Mac

Mimolid works without this step. Set it up if you want to get more out of it: you can see and control the closed MacBook from another Mac, much like a Mac mini without a display.

**On the MacBook that stays closed (once)**

1. Open System Settings > General > Sharing.
2. Turn on **Screen Sharing**. If **Remote Management** is on, turn it off first, because the two cannot run together.
3. Click ⓘ next to it and check that your user is allowed.

**On the Mac you connect from**

1. Make sure both Macs are on the same network and Mimolid is on.
2. In the Mimolid menu on the closed MacBook, open **Access from Other Devices** and copy the `vnc://` address before you close the lid.
3. In Finder, press Cmd + K, enter the address (`vnc://your-mac.local`) and sign in with that Mac's user name and password.

Tips:

- If both Macs have Apple silicon and macOS 14 or later, choose **High Performance** when you connect for a smoother picture.
- If you see a black screen with the lid closed, try High Performance, leave the lid slightly open, or plug in an HDMI dummy plug.
- To connect from outside your home, install a VPN such as Tailscale on both Macs and use the address it gives you. Do not expose Screen Sharing directly to the internet.

## Languages

The app follows your system language: English, Turkish, German, French and Spanish. Any other language falls back to English.

To add one, copy `Resources/en.lproj`, translate the strings, and add the language to `CFBundleLocalizations` in `Info.plist`.

## Install

Requires macOS 13 or later. **You do not need to build it yourself.**

1. Download the app and unzip it:
   - Apple silicon (M1 or later): [Mimolid-arm64.zip](https://github.com/rootofarch/Mimolid/releases/latest/download/Mimolid-arm64.zip)
   - Intel, or if you are not sure: [Mimolid.zip](https://github.com/rootofarch/Mimolid/releases/latest/download/Mimolid.zip), which works on both
2. Move `Mimolid.app` to Applications and open it.
3. macOS blocks the first launch. Allow it once as described in [If macOS blocks the app](#if-macos-blocks-the-app).
4. Approve once when you first turn the mode on. If Touch ID for `sudo` is enabled on your Mac, your fingerprint is enough. Otherwise macOS asks for your password. After that, nothing is asked again. See [Permissions](#permissions).

To have it start automatically, choose **Start at Login** in the menu.

### If macOS blocks the app

> Apple could not verify “Mimolid” is free of malware that may harm your Mac or compromise your privacy.

This message means that Apple has not checked the app, not that malware was found. Mimolid is not notarized, which requires a paid Apple developer membership.

1. In the warning, click **Done**. Do not click **Move to Trash**.
2. Open **System Settings > Privacy & Security** and scroll to the bottom.
3. Next to the message about Mimolid, click **Open Anyway**, then confirm with your password or fingerprint.

If you do not see the button, try to open the app again, then go back to Settings. You do this once for each version you download. If you would rather not allow it, [build the app yourself](#build-from-source).

## Build from source

Build it yourself if you want to change the code or prefer not to use the prebuilt app. You need Apple's Command Line Tools, not the full Xcode.

```bash
xcode-select --install   # if the tools are missing
git clone https://github.com/rootofarch/Mimolid.git
cd Mimolid
./build.sh
open build/Mimolid.app
```

The script produces one app for both Apple silicon and Intel. An app you built yourself does not need the "Open Anyway" step.

## How it works

- Turning the mode on runs `pmset -a disablesleep 1`. Turning it off runs `pmset -a disablesleep 0`.
- While the mode is on, the app checks the power source, battery, temperature and time left every 15 seconds.
- If the app crashes, a small helper process restores normal sleep.
- The app itself makes no internet connections and collects no data.

| File | Contents |
| --- | --- |
| `Sources/main.swift` | The whole app |
| `Resources/` | Icon, translations and `Info.plist` |
| `docs/` | Website, README images and the script that draws them |
| `build.sh` | Build and packaging |
| `.github/workflows/build.yml` | Automatic builds and releases on GitHub |

## Permissions

Changing `disablesleep` requires administrator rights. To avoid asking every time, the app adds `/etc/sudoers.d/mimolid-<user id>`, which allows only these two commands without a password:

```
/usr/bin/pmset -a disablesleep 1
/usr/bin/pmset -a disablesleep 0
```

macOS itself asks for your password or fingerprint. The app never sees either.

To use Touch ID for that first approval, enable Touch ID for `sudo` beforehand (macOS 14 or later):

```bash
sed "s/^#auth/auth/" /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local
```

This is not specific to the app: it applies to every `sudo` command in Terminal. It overwrites the file if you already have one.

## Uninstall

Turn off **Start at Login**, quit the app, delete it, then run:

```bash
sudo pmset -a disablesleep 0
sudo rm /etc/sudoers.d/mimolid-$(id -u)
```

## Caution

- Do not put the Mac in a bag while the mode is on. A Mac running with its lid closed needs airflow.
- If the Mac shuts down unexpectedly, the sleep setting may stay on. Opening the app once fixes it.

## Contributing

Bug reports and pull requests are welcome. When reporting a bug, include your macOS version and Mac model.

To publish a release, raise the version in `Resources/Info.plist` and push a tag such as `v1.1.1`. GitHub Actions builds the app and adds it to Releases.

## License

[MIT](LICENSE). This project is not affiliated with Apple. Mac, Mac mini, iPhone, iPad and MacBook are trademarks of Apple Inc.
