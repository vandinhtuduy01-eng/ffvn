# FFVN Simulator (iOS 16+ / SwiftUI + SpriteKit)

Standalone Aim Trainer and Visible-Only ESP Visualization Simulator for iPhone and iPad.
No root, no jailbreak, no private APIs, no modification of Free Fire VN.

## Cach 1: Build tu dong ra file .ipa tren Windows (GitHub Actions)

1. Giai nen `FFVNSimulator-v2.zip`.
2. Tao mot repo trong tren GitHub (Public hoac Private).
3. Chay file `push_to_github.bat` va dan link repo GitHub (hoac dung `git push` thu cong).
4. Vao tab **Actions** tren GitHub -> doi workflow **Build Unsigned iOS IPA** chay xong (~2-4 phut).
5. Tai file `FFVNSimulator.ipa` o muc **Artifacts**.
6. Dung **Sideloadly** / **AltStore** / **SideStore** tren Windows de ky bang Apple ID va cai thang len iPhone/iPad.

## Cach 2: Build truc tiep tren macOS + Xcode 15/16

```bash
brew install xcodegen
xcodegen generate
open FFVNSimulator.xcodeproj
```

Chon Team trong **Signing & Capabilities** -> cam iPhone -> nhan **Cmd + R**.
