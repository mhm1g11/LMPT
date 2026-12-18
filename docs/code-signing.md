# Code signing policy

Free code signing provided by [SignPath.io](https://about.signpath.io), certificate by [SignPath Foundation](https://signpath.org).

## What is signed

Only the Windows release files that this project builds from its own source code are signed:

- `LMPT!.exe`, the application inside the installer
- `LMPT-Setup-<version>.exe`, the installer
- `LMPT-<version>-portable.exe`, the portable single-file build

They are built on GitHub-hosted runners by the [Windows release workflow](../.github/workflows/windows-release.yml) from the tagged source in this repository, and SignPath checks that origin before signing. Third-party libraries bundled with the application (Qt, PDFium and the Python runtime, for example) keep their upstream signatures or stay unsigned. The macOS build is not signed by SignPath.

## Team roles

LMPT! is maintained by one person, who holds every role:

- Committers and reviewers: [Mats Marquardt (@mhm1g11)](https://github.com/mhm1g11)
- Approvers: [Mats Marquardt (@mhm1g11)](https://github.com/mhm1g11)

Changes from anyone else arrive as pull requests and are reviewed before they are merged. Every signing request is approved by hand in SignPath before a release is signed. Team members use multi-factor authentication for GitHub and SignPath.

## Privacy

See [Privacy](../README.md#privacy-and-document-quality). LMPT! processes documents on your computer and never uploads them. Its only network request of its own is the update check, which asks github.com for the latest release number when the app starts; no document or personal data is sent. The installer asks whether to turn it on, and it can be switched off at any time under **About LMPT!**. On a Mac without LibreOffice, LMPT! downloads LibreOffice from documentfoundation.org only after you agree to it.

## Installing and uninstalling

The installer needs no administrator rights. Uninstall LMPT! from **Settings > Apps > Installed apps** (or **Add or remove programs**); this removes the application and its file associations. Your saved signatures in your user folder are kept unless you delete them.
