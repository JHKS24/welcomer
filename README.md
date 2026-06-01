# Welcomer

Welcomer is a small macOS app for reviewing files and removing only Apple's
Gatekeeper quarantine extended attribute, `com.apple.quarantine`.

It is for files you already trust but macOS refuses to open with messages like
"Apple could not verify this file is free of malware." Welcomer does not scan
for malware, bypass system security settings, or disable Gatekeeper.

## Features

- Drag and drop files or folders for review.
- Shows the source host when macOS saved `com.apple.metadata:kMDItemWhereFroms`.
- Removes only `com.apple.quarantine` from selected eligible items.
- Refuses symlinks, read-only volumes, and protected system paths.
- Supports English, Korean, and system language selection.
- Runs locally with no telemetry, no network calls, and no file upload.

## Safety Notes

Use Welcomer only when you trust the file and understand where it came from.
Removing quarantine allows macOS to open the item without the original
quarantine warning, but it does not make the item safe.

Welcomer intentionally does not:

- disable Gatekeeper globally
- remove other extended attributes
- request administrator privileges
- upload files or file metadata
- auto-process files without review

## Build

Requirements:

- macOS 14 or newer
- Xcode command line tools
- Swift 6.1 or newer

```bash
swift test
bash script/build_and_run.sh install
```

The generated app is ad-hoc signed for local testing. A public binary release
should be Developer ID signed, hardened-runtime enabled, and notarized.

## Usage

1. Open Welcomer.
2. Drop trusted files into the window, or choose files from the button.
3. Review the file list, origin, and quarantine status.
4. Select only the items you want to change.
5. Press **Remove quarantine**.

## Korean

한국어 README는 [README.ko.md](README.ko.md)를 참고하세요.
