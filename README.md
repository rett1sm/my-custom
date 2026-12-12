# Rettogram

Rettogram is an iOS Telegram-client modification prototype with a black-and-red interface.

## Current scope

This repository is being repurposed from the MyCustom SwiftUI school-organizer prototype. The current app is a UI prototype, not yet a working Telegram client. Telegram networking, authentication, synchronization, and Telegram-specific features are not implemented.

Planned modules:
- Rettogram settings hub and black/red theme customization
- Privacy controls and Ghost Mode (only where Telegram's client/server behavior permits)
- Local deleted-message archive: can preserve messages already delivered to this device before they are deleted; it cannot retrieve messages that were never received or recover data from another person's device
- Channel post feed and swipe navigation
- Account management within Telegram's supported limits
- Sticker and emoji tools
- Material-style music player UI
- Rettogram badge and app identity

## Build

The app is built with SwiftUI and XcodeGen.

```sh
brew install xcodegen
xcodegen generate
open Rettogram.xcodeproj
```

GitHub Actions builds an unsigned iOS IPA on push to `main` or manually from Actions. The artifact is named `Rettogram-unsigned-IPA`.

The IPA is unsigned and must be installed with a compatible sideloading tool. A working Telegram client requires integration with Telegram's source code and compliant API configuration; this prototype does not yet provide that.
