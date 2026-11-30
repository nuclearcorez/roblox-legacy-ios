#!/usr/bin/env python3
"""Verify that an IPA contains an iOS app executable built for ARMv7/iOS 6.1.4+."""
import argparse
import plistlib
import struct
import sys
import zipfile

# Mach-O magic values (both endian forms).
FAT_MAGIC = 0xCAFEBABE
FAT_CIGAM = 0xBEBAFECA
MH_MAGIC = 0xFEEDFACE
MH_CIGAM = 0xCEFAEDFE
CPU_TYPE_ARM = 12
CPU_SUBTYPE_ARM_V7 = 9
LC_VERSION_MIN_IPHONEOS = 0x25
LC_BUILD_VERSION = 0x32
PLATFORM_IOS = 2


def read_macho(data):
    if len(data) < 28:
        raise ValueError("Executable is too small to be a Mach-O file")
    magic_be = struct.unpack_from(">I", data, 0)[0]
    if magic_be in (FAT_MAGIC, FAT_CIGAM):
        endian = ">" if magic_be == FAT_MAGIC else "<"
        nfat = struct.unpack_from(endian + "I", data, 4)[0]
        for i in range(nfat):
            off = 8 + i * 20
            cputype, subtype, offset, size, align = struct.unpack_from(endian + "IIIII", data, off)
            if cputype == CPU_TYPE_ARM and (subtype & 0xFF) == CPU_SUBTYPE_ARM_V7:
                return read_macho(data[offset:offset + size])
        raise ValueError("No ARMv7 slice found in fat executable")

    magic_le = struct.unpack_from("<I", data, 0)[0]
    if magic_le == MH_MAGIC:
        endian = "<"
    elif magic_le == MH_CIGAM:
        endian = ">"
    else:
        raise ValueError("Unsupported Mach-O format (expected 32-bit ARM executable)")

    magic, cputype, cpusubtype, filetype, ncmds, sizeofcmds, flags = struct.unpack_from(endian + "IiiIIII", data, 0)
    if cputype != CPU_TYPE_ARM or (cpusubtype & 0xFF) != CPU_SUBTYPE_ARM_V7:
        raise ValueError("Executable is not ARMv7 (32-bit ARM)")
    cursor = 28
    minos = None
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack_from(endian + "II", data, cursor)
        if cmdsize < 8 or cursor + cmdsize > len(data):
            raise ValueError("Malformed Mach-O load command")
        if cmd == LC_VERSION_MIN_IPHONEOS:
            _, _, version, sdk = struct.unpack_from(endian + "IIII", data, cursor)
            minos = version
        elif cmd == LC_BUILD_VERSION:
            _, _, platform, version, sdk, ntools = struct.unpack_from(endian + "IIIIII", data, cursor)
            if platform == PLATFORM_IOS:
                minos = version
        cursor += cmdsize
    return minos


def version_tuple(value):
    return ((value >> 16) & 0xFFFF, (value >> 8) & 0xFF, value & 0xFF)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("ipa")
    args = parser.parse_args()
    with zipfile.ZipFile(args.ipa) as ipa:
        plist_names = [n for n in ipa.namelist() if n.endswith(".app/Info.plist")]
        if not plist_names:
            raise ValueError("No .app/Info.plist found in IPA")
        plist_name = plist_names[0]
        info = plistlib.loads(ipa.read(plist_name))
        executable = info.get("CFBundleExecutable")
        if not executable:
            raise ValueError("CFBundleExecutable missing from Info.plist")
        binary_name = plist_name.rsplit("/", 1)[0] + "/" + executable
        minos = read_macho(ipa.read(binary_name))
        if minos is not None and version_tuple(minos) > (6, 1, 4):
            raise ValueError("Minimum iOS version is newer than 6.1.4: " + str(version_tuple(minos)))
        print("PASS: ARMv7 executable; minimum iOS version " +
              (str(version_tuple(minos)) if minos is not None else "not encoded in recognized load command"))
        if minos is None:
            print("WARNING: Could not verify minimum iOS version from Mach-O load commands")
            return 2
        return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, KeyError, zipfile.BadZipFile) as exc:
        print("FAIL:", exc, file=sys.stderr)
        sys.exit(1)
