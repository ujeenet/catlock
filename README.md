# catlock

A macOS menu bar app that locks the keyboard when a cat steps on it.

## Install

    brew tap ujeenet/catlock https://github.com/ujeenet/catlock
    brew install --HEAD ujeenet/catlock/catlock
    brew services start catlock

Then allow catlock in System Settings → Privacy & Security → Accessibility.

## What counts as a cat

- 4 or more neighbouring keys held at once
- 3 neighbouring keys held for half a second
- 5 or more keys held anywhere

Unlock by typing `human` (the physical keys, in any input language) or clicking **Unlock**.
Use **Pause cat detection** in the menu bar for games.

## Limits

- Keys pressed before the cat is recognised still reach the active app.
- A cat pressing only one or two keys is not detected.
- The power button cannot be blocked.
- macOS hides typing from catlock while a password field is active.
- After an upgrade you may need to remove and re-add catlock in Accessibility.

## Develop

    swift test
    swift run catlock
