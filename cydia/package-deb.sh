#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "Usage: bash cydia/package-deb.sh /path/to/RobloxLegacy.app [output.deb]" >&2
  exit 2
fi

APP_PATH="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
OUTPUT_PATH="${2:-$PWD/RobloxLegacy_0.1.0_iphoneos-arm.deb}"

if [ ! -d "$APP_PATH" ]; then
  echo "App bundle not found: $APP_PATH" >&2
  exit 1
fi
if ! command -v dpkg-deb >/dev/null 2>&1; then
  echo "dpkg-deb is required (install dpkg on the build machine)." >&2
  exit 1
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
APP_DEST="$STAGE/Applications/RobloxLegacy.app"
mkdir -p "$APP_DEST"
cp -a "$APP_PATH/." "$APP_DEST/"

python3 - "$APP_DEST" <<'PY'
import os, plistlib, struct, sys

app = sys.argv[1]
plist_path = os.path.join(app, "Info.plist")
if not os.path.isfile(plist_path):
    raise SystemExit("ERROR: Info.plist is missing from the app bundle.")
with open(plist_path, "rb") as f:
    info = plistlib.load(f)

if info.get("CFBundleIdentifier") != "com.nuclearcorez.RobloxLegacy":
    raise SystemExit("ERROR: Unexpected CFBundleIdentifier.")
exe = info.get("CFBundleExecutable")
if not exe or "/" in exe or "\\" in exe:
    raise SystemExit("ERROR: Invalid CFBundleExecutable in Info.plist.")
binary = os.path.join(app, exe)
if not os.path.isfile(binary):
    raise SystemExit("ERROR: App executable is missing: " + str(exe))

minimum = tuple(int(x) for x in str(info.get("MinimumOSVersion", "0")).split("."))
if minimum > (6, 1, 4):
    raise SystemExit("ERROR: MinimumOSVersion is newer than iOS 6.1.4.")

data = open(binary, "rb").read(4096)
armv7 = False
if len(data) >= 12 and data[:4] in (b"\\xce\\xfa\\xed\\xfe", b"\\xfe\\xed\\xfa\\xce"):
    endian = "<" if data[:4] == b"\\xce\\xfa\\xed\\xfe" else ">"
    cpu, subtype = struct.unpack_from(endian + "II", data, 4)
    armv7 = cpu == 12 and (subtype & 0xff) == 9
elif len(data) >= 8 and data[:4] in (b"\\xca\\xfe\\xba\\xbe", b"\\xbe\\xba\\xfe\\xca"):
    endian = ">" if data[:4] == b"\\xca\\xfe\\xba\\xbe" else "<"
    count = struct.unpack_from(endian + "I", data, 4)[0]
    if count > 64:
        raise SystemExit("ERROR: Invalid universal Mach-O header.")
    for i in range(count):
        offset = 8 + i * 20
        if len(data) < offset + 20:
            break
        cpu, subtype = struct.unpack_from(endian + "II", data, offset)
        if cpu == 12 and (subtype & 0xff) == 9:
            armv7 = True
            break

if not armv7:
    raise SystemExit("ERROR: Executable does not contain a 32-bit ARMv7 Mach-O slice.")

print("Validated bundle ID, minimum OS, executable, and ARMv7 slice.")
PY

mkdir -p "$STAGE/DEBIAN"
cat > "$STAGE/DEBIAN/control" <<'CONTROL'
Package: com.nuclearcorez.robloxlegacy
Name: Roblox Legacy
Version: 0.1.0
Architecture: iphoneos-arm
Description: Independent legacy iOS client research prototype.
Maintainer: nuclearcorez
Section: Applications
Priority: optional
Depends: firmware (>= 6.0)
CONTROL

mkdir -p "$(dirname "$OUTPUT_PATH")"
dpkg-deb --root-owner-group --build "$STAGE" "$OUTPUT_PATH"
echo "Created package: $OUTPUT_PATH"
