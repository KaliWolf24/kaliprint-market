# KaliPrint Market

Native SwiftUI iOS marketplace for Bambu Lab 3D prints, handmade arts and crafts, print-on-demand merch, creator listings, and a free Ask & Request desk.

- **Display name:** KaliPrint Market
- **Bundle ID:** `com.kaliwolf24.kaliprintmarket`
- **Team ID:** `C5PX8J9HPN`
- **Version:** 1.0 (1)
- **Minimum iOS:** 16.0
- **Swift:** 5.9

## Generate the Xcode project

```bash
brew install xcodegen
xcodegen generate
open KaliPrintMarket.xcodeproj
```

`xcodegen generate` reads `project.yml` and produces `KaliPrintMarket.xcodeproj`.

## App structure

Five tabs:

1. **Market** — category pills for All, 3D Prints, Arts & Crafts, Shirts & Apparel, Stickers & Merch, and Creator Drops, with filament, material, and garment options.
2. **Studio** — live mockups for POD merch and physical product bases, Photos artwork import, text layers, emblem stamps, drag/pinch/rotate, Design Locker, PNG export, cart, and Ask attachments.
3. **Ask** — free Q&A and custom commission desk with quick picks for Custom 3D Print, Handmade Art / Craft, Custom Shirt / Hoodie, and Custom Stickers. Digital custom content stays here with no in-app digital checkout.
4. **Cart** — physical goods only, shipping address, order reference (`KPM-XXXX`), and direct payment instructions for Venmo `@KatieSchley`, Chime `$KaliSnow69`, and X Money `@KaliSnow24`.
5. **Creator** — PIN-protected admin studio for publishing finished 3D prints, crafts, or POD merch from Camera Roll, answering requests, managing orders, and JSON backup via ShareLink.

Store data is persisted as Codable JSON in Application Support.

## CI and TestFlight

- `.github/workflows/ios-ci.yml` builds the app for iOS Simulator on every push and pull request.
- `.github/workflows/ios-release.yml` is a manual `workflow_dispatch` archive/export/upload workflow.

Release secrets:

- `APPLE_P12_BASE64`
- `APPLE_P12_PASSWORD`
- `APPLE_PROVISIONING_PROFILE_BASE64`
- `ASC_KEY_ID`
- `ASC_ISSUER_ID`
- `ASC_PRIVATE_KEY_BASE64`

Physical 3D prints, handmade crafts, and print-on-demand goods use direct payment instructions permitted for physical goods. Custom content requests remain a free Q&A flow.
