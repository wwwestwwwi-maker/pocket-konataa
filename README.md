# Pocket Konata iOS

The project is intentionally flat so files can be uploaded individually through GitHub's web interface.

Upload every root-level file to the repository root:
- PocketKonataApp.swift
- project.yml
- KonataIdle.png
- KonataTalk.jpg
- Burger.jpg
- Cola.png
- Shower.jpg
- konata_voice.mp3
- AppIcon.png

Create `.github/workflows/Build.yml` and paste the workflow from this archive's `.github/workflows/Build.yml`.

GitHub Actions generates the AppIcon asset catalog automatically, runs XcodeGen, builds the native SwiftUI app, and uploads an unsigned IPA artifact.

The IPA is unsigned and needs signing with a valid Apple certificate/provisioning profile or an authorized sideloading method before installation.
