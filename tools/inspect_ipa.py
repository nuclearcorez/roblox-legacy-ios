#!/usr/bin/env python3
"""Inspect IPA metadata and filtered static code hints; never publish app binaries."""
import hashlib
import plistlib
import re
import struct
import sys
import zipfile
from pathlib import PurePosixPath
from urllib.parse import urlsplit

CPU_NAMES = {12: "ARM (32-bit)", 0x0100000C: "ARM64", 7: "x86", 0x01000007: "x86_64"}
KEYWORDS = re.compile(r"(roblox|game|join|place|asset|player|network|http|session|auth|login|ticket|socket|telemetry|chat|render|engine|controller)", re.I)

def macho_architectures(data):
    if len(data) < 8:
        return ["Not a Mach-O executable (header too short)"]
    magic = data[:4]
    if magic in (b"\\xca\\xfe\\xba\\xbe", b"\\xbe\\xba\\xfe\\xca"):
        endian = ">" if magic == b"\\xca\\xfe\\xba\\xbe" else "<"
        count = struct.unpack(endian + "I", data[4:8])[0]
        result = []
        for i in range(min(count, 32)):
            off = 8 + i * 20
            if off + 20 > len(data):
                break
            cpu, subtype, offset, size, align = struct.unpack(endian + "iiIII", data[off:off+20])
            result.append(CPU_NAMES.get(cpu, "CPU " + hex(cpu)) + " (fat slice)")
        return sorted(set(result)) or ["Fat Mach-O (slices unreadable)"]
    if magic in (b"\\xce\\xfa\\xed\\xfe", b"\\xcf\\xfa\\xed\\xfe"):
        endian = "<"
    elif magic in (b"\\xfe\\xed\\xfa\\xce", b"\\xfe\\xed\\xfa\\xcf"):
        endian = ">"
    else:
        return ["Unrecognized executable format"]
    cpu = struct.unpack(endian + "I", data[4:8])[0]
    return [CPU_NAMES.get(cpu, "CPU " + hex(cpu))]

def inspect(path):
    out = ["", "## " + path, ""]
    digest = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            digest.update(chunk)
    out += ["- SHA-256: " + digest.hexdigest()]
    try:
        z = zipfile.ZipFile(path)
    except Exception as exc:
        return out + ["- ERROR: IPA is not a readable ZIP: " + str(exc)]
    with z:
        names = z.namelist()
        plist_paths = [n for n in names if n.startswith("Payload/") and n.endswith(".app/Info.plist")]
        if not plist_paths:
            return out + ["- ERROR: No Payload/*.app/Info.plist found."]
        for plist_path in plist_paths:
            info = plistlib.loads(z.read(plist_path))
            executable = info.get("CFBundleExecutable", "")
            app_dir = str(PurePosixPath(plist_path).parent)
            exe_path = app_dir + "/" + executable
            out += [
                "- Bundle ID: " + str(info.get("CFBundleIdentifier", "unknown")),
                "- App version: " + str(info.get("CFBundleShortVersionString", "unknown")),
                "- Build: " + str(info.get("CFBundleVersion", "unknown")),
                "- Minimum iOS: " + str(info.get("MinimumOSVersion", "not declared")),
                "- Executable: " + str(executable),
            ]
            if exe_path in names:
                binary = z.read(exe_path)
                out.append("- Executable architectures: " + ", ".join(macho_architectures(binary)))
                candidates = set()
                for match in re.findall(rb"https?://[^\\x00\\s\\\"'<>]{8,300}", binary):
                    try:
                        u = urlsplit(match.decode("ascii", "ignore"))
                        if u.hostname:
                            candidates.add(u.hostname + (u.path[:100] if u.path else "/"))
                    except Exception:
                        pass
                if candidates:
                    out.append("- Embedded URL host/path hints (not proof endpoints still work):")
                    out.extend("  - " + item for item in sorted(candidates)[:60])
                # Only emit filtered identifiers/symbol-like strings, never arbitrary strings,
                # query values, cookies, tokens, or binary data.
                strings = set()
                for raw in re.findall(rb"[A-Za-z_][A-Za-z0-9_.$:+/-]{3,100}", binary):
                    value = raw.decode("ascii", "ignore")
                    if KEYWORDS.search(value) and not value.lower().startswith(("http://", "https://")):
                        strings.add(value)
                if strings:
                    out.append("- Filtered code/string hints (static clues only; not proof of live functionality):")
                    out.extend("  - " + item for item in sorted(strings)[:100])
            else:
                out.append("- Executable file was not found at the Info.plist path.")
            frameworks = sorted({str(PurePosixPath(n).relative_to(app_dir).parts[1]) for n in names
                                 if n.startswith(app_dir + "/Frameworks/") and len(PurePosixPath(n).relative_to(app_dir).parts) > 1})
            if frameworks:
                out.append("- Bundled frameworks: " + ", ".join(frameworks[:40]))
            out.append("- Embedded provisioning profile: " + ("yes" if app_dir + "/embedded.mobileprovision" in names else "no"))
    return out

if __name__ == "__main__":
    report = ["# Roblox Legacy IPA inspection", "",
              "Generated by GitHub Actions. Reports metadata, URL host/path hints, and filtered identifier-like strings only.",
              "No app binaries, credentials, or proprietary resources are published in this report.", ""]
    for ipa in sys.argv[1:]:
        report.extend(inspect(ipa))
    with open("ipa-analysis.md", "w", encoding="utf-8") as f:
        f.write("\\n".join(report) + "\\n")
    print("\\n".join(report))
