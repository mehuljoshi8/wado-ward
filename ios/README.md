# Wado Ward (iPhone, v0.1)

Sign in with a name, scan clothes with the camera or a photo, and dress a mannequin.
Everything runs on the phone: closets are stored in the app's Documents folder, and scanning
uses Apple's Vision framework (no network, no external model, no LLM).

## Build and install
1. `brew install xcodegen`
2. `cd ios && xcodegen generate && open WadoWard.xcodeproj`
3. In Xcode: select the WadoWard target, then Signing & Capabilities, and pick your Apple ID as the Team.
   Change the bundle id (`com.wadoward.app`) if Xcode says it is taken.
4. On the iPhone: Settings, Privacy & Security, Developer Mode on. Plug it in, select it as the run
   destination and press Run. Trust the developer profile under Settings, General, VPN & Device Management.
   With a free Apple ID the app stops launching after 7 days; run it again from Xcode to renew it.

## Tests
Product code is written test-first. Run `Cmd-U` in Xcode, or:
`xcodebuild test -scheme WadoWard -destination 'platform=iOS Simulator,name=iPhone 15'`

## Known limits
- Background removal needs iOS 17 and may not work on the Simulator; the app then uses the whole photo.
- The garment kind is a guess from Apple's general image labels and is not clothing-specific. You confirm it.
- The mannequin is a flat 2D dress-up, not a 3D body fit.
- Sign-in is local to the phone. It is not the web app's backend yet.

## Look
Clean system look (light and dark mode) with four flat accent colors: brown, green, red and mustard.
Palette lives in `WadoWard/Theme/Theme.swift`; `ThemeTests` checks that button labels stay readable.
