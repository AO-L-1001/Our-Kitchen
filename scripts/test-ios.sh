#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for tool in xcodegen xcodebuild xcrun python3; do
  command -v "$tool" >/dev/null || { echo "Missing $tool. Use macOS with full Xcode, iOS Simulator and XcodeGen." >&2; exit 2; }
done
xcodebuild -version
xcodegen --version
xcodegen generate
device="${SIMULATOR_ID:-}"
if [[ -z "$device" ]]; then
  device=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
choices = [(tuple(map(int, runtime.split("iOS-")[-1].split("-"))), d["udid"])
           for runtime, group in devices.items() if ".iOS-" in runtime
           for d in group if d["name"].startswith("iPhone")]
if not choices or max(choices)[0] < (17,):
    sys.exit("Install an iOS 17+ iPhone simulator")
print(max(choices)[1])')
fi
xcodebuild test -project Yumplz.xcodeproj -scheme Yumplz -configuration Debug \
  -destination "platform=iOS Simulator,id=$device" \
  -resultBundlePath "$(mktemp -d)/Yumplz.xcresult" CODE_SIGNING_ALLOWED=NO
