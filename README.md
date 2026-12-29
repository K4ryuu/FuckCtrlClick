# FuckCtrlClick

Crouch with Ctrl, shoot with left click, and macOS turns it into a right click.
This stops that, everywhere or only in the apps you pick.

A tiny native menu bar app. No Electron, no telemetry, no network code at all.

Requires macOS 14 (Sonoma) or newer. Universal binary, Apple Silicon and Intel.

## Why

macOS has no setting to turn this off, and I didn't want anyone to have to pay
for an app this basic. So here it is, free and open source.

## What it does

- Ctrl + left click stays a plain left click. Real right clicks are untouched.
- Works everywhere out of the box. Turn **Everywhere** off to pick the apps
  yourself, Ctrl + click then behaves as usual in all the others.
- With your own list the filter is off while none of those apps is in front,
  and macOS sends it no events at all.

## Install

**1. Download** the latest `FuckCtrlClick-x.y.z.dmg` from
[Releases](../../releases).

**2. Open the DMG and drag FuckCtrlClick into your Applications folder.**

**3. Open it once.** macOS blocks it, because it is not signed with a paid Apple
Developer certificate. Go to **System Settings → Privacy & Security**, scroll
down and click **Open Anyway**. On macOS 14 you can also right-click the app and
choose Open.

If macOS says the app is damaged, clear the download flag by hand:

```bash
xattr -dr com.apple.quarantine /Applications/FuckCtrlClick.app
```

**4. Allow it** in **System Settings → Privacy & Security → Accessibility**. It
starts working as soon as you switch to another app.

**Upgrading?** Quit the app, replace it and open the new one. macOS can block the
new download once more (step 3), but the Accessibility permission stays.

## Use

Click the menu bar icon:

| Item | What it does |
|---|---|
| Everywhere | Covers every app, on by default. Your list is kept |
| App names | With Everywhere off: your apps, plus the one in front. Click to add or remove |
| Open at Login | Starts with your Mac |
| Show in Menu Bar | Turn it off to hide the icon. Open the app again to get the menu back |

## Privacy

- It sees presses and releases of the left mouse button, with your own list only
  in those apps. No keys, no mouse movement, no other buttons.
- It saves the menu settings, nothing else, and sends nothing anywhere.
- Accessibility is the only permission it needs. macOS requires it for changing
  a click.

## Games and anti-cheat

It does not automate anything or touch the game, it only removes one flag from
your own click. No anti-cheat vendor has approved it though, so using it in
online games is at your own risk.

## Building it yourself

Needs Xcode 26 or its command line tools.

```bash
git clone https://github.com/K4ryuu/FuckCtrlClick.git
cd FuckCtrlClick
swift test
./scripts/build-app.sh
ditto dist/FuckCtrlClick.app /Applications/FuckCtrlClick.app
```

With a signing identity in your keychain (a free Apple Development one is
enough) the permission is tied to the app id and your team, so it survives
rebuilds and renewed certificates.

`./scripts/publish-release.sh` cuts a release: it builds the DMG, takes the notes
from [CHANGELOG.md](CHANGELOG.md), then tags and uploads after asking.

## Thanks

[DisableCtrlClick](https://github.com/achendev/DisableCtrlClick) does the same
system-wide and showed that the approach works.

## License

MIT. See [LICENSE](LICENSE).
