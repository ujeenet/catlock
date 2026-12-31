# 🐈🔒 catlock

**Your cat walks on the keyboard. Your Mac says no.**

catlock is a tiny macOS menu bar app. It notices when keys are pressed the way a paw
presses them, locks the keyboard, purrs, and waits for a human.

## Install

You need macOS 13 (Ventura) or later and [Homebrew](https://brew.sh). catlock installs
prebuilt, so Xcode is not needed. On Intel Macs, Homebrew also needs Apple's Command Line
Tools (`xcode-select --install`).

### 1. Install and start it

Run these in Terminal:

```sh
brew tap ujeenet/catlock https://github.com/ujeenet/catlock
brew install ujeenet/catlock/catlock
brew services start catlock
```

catlock now starts by itself every time you log in.

### 2. Allow it to watch the keyboard

1. Open **System Settings → Privacy & Security → Accessibility**.
2. If **catlock** is in the list, switch it on. If it is not, click **+**, press **⌘⇧G**,
   paste the path below and add it:
   - Apple silicon: `/opt/homebrew/opt/catlock/bin/catlock`
   - Intel: `/usr/local/opt/catlock/bin/catlock`
3. Restart it:

   ```sh
   brew services restart catlock
   ```

### 3. Check that it works

The menu bar shows 🐈. If it shows 🐈⚠️, see [Troubleshooting](#troubleshooting).

## Try it

Press `q` `w` `a` `s` together with your palm. The keyboard locks, a cat appears and you hear purring.
Type `human` to get it back.

## Unlocking

Type `human` or click **Unlock**. catlock reads the physical keys, so this works in any
input language. The mouse and trackpad are never locked, and the purring stops when you unlock.

The purr plays only when catlock detects a cat, not when you lock the keyboard by hand.
If a paw lands on a keyboard you locked by hand, it starts purring.

## What counts as a cat

| What happens | Locks |
| --- | --- |
| 5 or more keys held anywhere | immediately |
| 4 or more neighbouring keys held | immediately |
| 3 neighbouring keys held | after half a second |
| 2 or more keys held anywhere | after 1 second |
| Trackpad or mouse button held without moving | after 2 seconds |

Modifier keys (⌘ ⌥ ⌃ ⇧) don't count.

A paw resting on the trackpad without clicking is only detected if you turn that on in
**Settings…**. It is off by default because your own resting thumb or palm can set it off, and
it relies on a private macOS framework that a future update could break.

## Tuning the rules

Choose **Settings…** in the menu bar. Changes apply immediately.

The settings are stored in `~/.config/catlock/rules.json`, which you can also edit by hand:

- `keys` is a list of rules; any one of them locks the keyboard. `count` is how many keys
  are held, `neighbours` whether they must touch, and `seconds` how long (0 is immediately).
- `trackpad.seconds` is how long a click must be held (0 turns this off), and
  `trackpad.movement` how far in points it may move before it counts as a drag.
- `trackpad.touchSeconds` is how long something must rest on the trackpad without clicking
  (0 turns this off).

If the file has a mistake, the menu shows ⚠️ and the previous rules stay in use (the
defaults, if catlock has just started). Delete the file to get the defaults back. For games
that hold two keys, use **Pause cat detection**.

## Menu bar

| Icon | Meaning |
| --- | --- |
| 🐈 | Watching |
| 🔒 | Keyboard locked |
| 🐈💤 | Detection paused |
| 🐈⚠️ | Waiting for Accessibility access |

- **Lock keyboard / Unlock keyboard**: lock by hand, for example to wipe the keys
- **Pause cat detection**: for games
- **Purr**: turn the purring on or off; a random recording plays until you unlock
- **Settings…**: change what counts as a cat
- **Quit catlock**

## Command line

```sh
catlock             # run in the foreground
catlock --purr      # hear six seconds of purring
catlock --preview   # see the lock window without locking
catlock --version
```

## Privacy

catlock needs Accessibility access to see and block key presses. It keeps only the keys
currently held down (and, while locked, the last five pressed) in memory. It writes no
keystrokes to disk and makes no network connections.

## Limits

- Keys pressed before the cat is recognised still reach the active app.
- A cat pressing only one or two keys is not detected.
- The power button cannot be blocked.
- macOS hides typing from catlock while a password field is active.

## Troubleshooting

**The icon is 🐈⚠️, or nothing locks, even though catlock is switched on in Accessibility.**
This happens after an update: macOS treats the new version as a different app, and the old
entry no longer applies.

1. In the Accessibility list, select every **catlock** entry and click **−**.
2. Add it again as in [step 2](#2-allow-it-to-watch-the-keyboard).
3. Run `brew services restart catlock`.

**There are several catlock entries in the list.** They are left over from earlier versions.
Remove them all and add catlock once.

## Update and uninstall

```sh
# update, then allow it again as described in Troubleshooting
brew update && brew upgrade catlock
brew services restart catlock

# uninstall
brew services stop catlock
brew uninstall catlock
brew untap ujeenet/catlock
```

After uninstalling, you can remove **catlock** from the Accessibility list.

## Development

```sh
swift test
swift run catlock
```

| File | Contents |
| --- | --- |
| `Sources/CatDetector/` | Paw and trackpad detection, default rules |
| `Sources/catlock/SettingsView.swift` | Settings window |
| `Sources/catlock/RulesFile.swift` | Loads and saves your rules |
| `Sources/catlock/KeyboardLock.swift` | Event tap that blocks the keyboard |
| `Sources/catlock/AppDelegate.swift` | Menu bar |
| `Sources/catlock/LockPanel.swift` | "Cat detected" window |
| `Sources/catlock/Purr.swift` | Picks and loops a purr recording |
| `Sources/catlock/CatView.swift` | Cat animation |
| `Sounds/` | Purr recordings |
| `Animation/` | Cat video |
| `Formula/catlock.rb` | Homebrew formula |

## Releasing

Needs full Xcode. In the commands below, replace `X.Y.Z` with the new version.

1. Change `version` in `Sources/catlock/main.swift`, commit and push.
2. `gh release create vX.Y.Z --generate-notes`
3. In `Formula/catlock.rb`, update `url` and `sha256` and delete the `bottle` block, then commit and push. Get the checksum with:

   ```sh
   curl -fsSL https://github.com/ujeenet/catlock/archive/refs/tags/vX.Y.Z.tar.gz | shasum -a 256
   ```

4. Build the bottle, copy it once for Apple silicon and once for Intel, and upload both:

   ```sh
   brew update
   brew uninstall catlock
   brew install --build-bottle ujeenet/catlock/catlock
   brew bottle --json --no-rebuild ujeenet/catlock/catlock
   cp catlock--X.Y.Z.*.bottle.tar.gz catlock-X.Y.Z.arm64_ventura.bottle.tar.gz
   cp catlock--X.Y.Z.*.bottle.tar.gz catlock-X.Y.Z.ventura.bottle.tar.gz
   gh release upload vX.Y.Z catlock-X.Y.Z.*.bottle.tar.gz
   ```

5. Add the `bottle` block back with the new `root_url` and checksum (`shasum -a 256` of the copied file), then commit and push.

## License

The code is [MIT licensed](LICENSE). The purr recordings are not covered by it; see below.

## Sound credits

Purr recordings from [Pixabay](https://pixabay.com/), used under the
[Pixabay Content License](https://pixabay.com/service/license-summary/), by
dragon-studio, feedthestraycats, freesound_community and tanweraman.
