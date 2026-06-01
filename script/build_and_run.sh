#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-run}"
APP_NAME="Welcomer"
BUNDLE_ID="io.github.JHKS24.Welcomer"
APP_VERSION="0.1.0"
MIN_SYSTEM_VERSION="14.0"
ICON_NAME="WelcomerIcon"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"
APP_BINARY="$APP_MACOS/$APP_NAME"
INFO_PLIST="$APP_CONTENTS/Info.plist"

cd "$ROOT_DIR"

pkill -x "$APP_NAME" >/dev/null 2>&1 || true

swift build --target "$APP_NAME"
BUILD_BINARY="$(swift build --show-bin-path)/$APP_NAME"

if [[ -z "$APP_BUNDLE" || "$APP_BUNDLE" != "$DIST_DIR"/*.app ]]; then
  echo "refusing to remove unexpected app bundle path: $APP_BUNDLE" >&2
  exit 2
fi

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_MACOS" "$APP_RESOURCES"
cp "$BUILD_BINARY" "$APP_BINARY"
chmod +x "$APP_BINARY"

ICON_SOURCE="$ROOT_DIR/Resources/AppIcon/$ICON_NAME.icns"
if [[ -f "$ICON_SOURCE" ]]; then
  cp "$ICON_SOURCE" "$APP_RESOURCES/$ICON_NAME.icns"
fi

LOCALIZATION_ROOT="$ROOT_DIR/Resources/Localizations"
if [[ -d "$LOCALIZATION_ROOT" ]]; then
  for localization in "$LOCALIZATION_ROOT"/*.lproj; do
    [[ -d "$localization" ]] && cp -R "$localization" "$APP_RESOURCES/"
  done
fi

cat >"$INFO_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleAllowMixedLocalizations</key>
  <true/>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleExecutable</key>
  <string>$APP_NAME</string>
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleLocalizations</key>
  <array>
    <string>en</string>
    <string>ko</string>
  </array>
  <key>CFBundleName</key>
  <string>$APP_NAME</string>
  <key>CFBundleDisplayName</key>
  <string>$APP_NAME</string>
  <key>CFBundleIconFile</key>
  <string>$ICON_NAME</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>$APP_VERSION</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>CFBundleDocumentTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeName</key>
      <string>Files</string>
      <key>CFBundleTypeRole</key>
      <string>Viewer</string>
      <key>LSHandlerRank</key>
      <string>Alternate</string>
      <key>LSItemContentTypes</key>
      <array>
        <string>public.item</string>
      </array>
    </dict>
  </array>
  <key>LSMinimumSystemVersion</key>
  <string>$MIN_SYSTEM_VERSION</string>
  <key>LSSupportsOpeningDocumentsInPlace</key>
  <true/>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

/usr/bin/codesign --force --deep --sign - "$APP_BUNDLE" >/dev/null

open_app() {
  /usr/bin/open -n "$APP_BUNDLE"
}

process_for_path() {
  local expected_path="$1"
  local pid path
  for pid in $(pgrep -x "$APP_NAME" 2>/dev/null || true); do
    path="$(ps -p "$pid" -o comm= | sed 's/^ *//')"
    if [[ "$path" == "$expected_path" ]]; then
      echo "$pid"
      return 0
    fi
  done
  return 1
}

wait_for_process_path() {
  local expected_path="$1"
  local deadline_seconds="${2:-8}"
  local waited=0
  local pid

  while [[ "$waited" -lt "$deadline_seconds" ]]; do
    if pid="$(process_for_path "$expected_path")"; then
      echo "$pid"
      return 0
    fi
    sleep 1
    waited=$((waited + 1))
  done

  echo "$APP_NAME did not launch from expected path: $expected_path" >&2
  ps -axo pid,comm | grep -F "$APP_NAME" >&2 || true
  return 1
}

wait_for_visible_window() {
  local pid="$1"
  local title="$2"
  APP_PID="$pid" WINDOW_TITLE="$title" swift -e '
import CoreGraphics
import Foundation

let pid = Int32(ProcessInfo.processInfo.environment["APP_PID"]!)!
let title = ProcessInfo.processInfo.environment["WINDOW_TITLE"]!
let deadline = Date().addingTimeInterval(5)
var found = false

repeat {
    let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], CGWindowID(0)) as? [[String: Any]] ?? []
    found = windows.contains { window in
        guard (window[kCGWindowOwnerPID as String] as? Int32) == pid else { return false }
        guard (window[kCGWindowLayer as String] as? Int) == 0 else { return false }
        return (window[kCGWindowName as String] as? String)?.contains(title) == true
    }
    if !found {
        Thread.sleep(forTimeInterval: 0.2)
    }
} while !found && Date() < deadline

if !found {
    fputs("Visible \(title) window did not appear\n", stderr)
    exit(1)
}
'
}

case "$MODE" in
  bundle|--bundle)
    /usr/bin/codesign --verify --deep --strict "$APP_BUNDLE"
    echo "$APP_BUNDLE"
    ;;
  run)
    open_app
    ;;
  --debug|debug)
    lldb -- "$APP_BINARY"
    ;;
  --logs|logs)
    open_app
    /usr/bin/log stream --info --style compact --predicate "process == \"$APP_NAME\""
    ;;
  install|--install)
    /usr/bin/codesign --verify --deep --strict "$APP_BUNDLE"
    INSTALLED_APP="/Applications/$APP_NAME.app"
    INSTALLED_BINARY="$INSTALLED_APP/Contents/MacOS/$APP_NAME"
    rm -rf "$INSTALLED_APP"
    cp -R "$APP_BUNDLE" "$INSTALLED_APP"
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$INSTALLED_APP" >/dev/null 2>&1 || true
    /usr/bin/open -b "$BUNDLE_ID"
    APP_PID="$(wait_for_process_path "$INSTALLED_BINARY" 8)"
    wait_for_visible_window "$APP_PID" "$APP_NAME"
    echo "installed: $INSTALLED_APP"
    ;;
  --verify|verify)
    /usr/bin/codesign --verify --deep --strict "$APP_BUNDLE"
    open_app
    APP_PID="$(wait_for_process_path "$APP_BINARY" 8)"
    wait_for_visible_window "$APP_PID" "$APP_NAME"
    echo "$APP_BUNDLE"
    ;;
  *)
    echo "usage: $0 [run|bundle|install|--debug|--logs|--verify]" >&2
    exit 2
    ;;
esac
