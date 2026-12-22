#!/usr/bin/env python3
"""List the stock 32-bit libraries that the 32-bit binaries of the ROM still need.

Walks DT_NEEDED from every 32-bit ELF in <vendor> and <system>/lib and prints, one
per line, "<dir>/<lib>" for each library that has to be copied from <stock_dir>...
Libraries that nobody provides are listed on stderr (most are optional or come from
the VNDK APEX).

usage: list_lib32.py <vendor> <system> <stock_dir>...
"""
import os
import struct
import sys

PT_LOAD, PT_DYNAMIC = 1, 2
DT_NEEDED, DT_STRTAB = 1, 5
# Provided by the linker or by /apex/com.android.runtime/lib/bionic
BIONIC = {"ld-android.so", "libc.so", "libdl.so", "libdl_android.so", "libm.so"}


def needed(path):
    """DT_NEEDED entries of a 32-bit little-endian ELF, or None for any other file."""
    try:
        with open(path, "rb") as f:
            if f.read(6) != b"\x7fELF\x01\x01":
                return None
            f.seek(0)
            data = f.read()
    except OSError:
        return None
    phoff, = struct.unpack_from("<I", data, 28)
    phentsize, phnum = struct.unpack_from("<HH", data, 42)
    segments = [struct.unpack_from("<8I", data, phoff + i * phentsize) for i in range(phnum)]
    dynamic = next((s for s in segments if s[0] == PT_DYNAMIC), None)
    if dynamic is None:
        return []
    names, strtab = [], None
    for offset in range(dynamic[1], dynamic[1] + dynamic[4], 8):
        tag, value = struct.unpack_from("<II", data, offset)
        if tag == 0:
            break
        if tag == DT_NEEDED:
            names.append(value)
        elif tag == DT_STRTAB:
            strtab = value
    if strtab is None:
        return []
    load = next(s for s in segments if s[0] == PT_LOAD and s[2] <= strtab < s[2] + s[4])
    base = load[1] + strtab - load[2]
    return [data[base + n:data.index(b"\0", base + n)].decode() for n in names]


def main():
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    vendor, system, *stock = sys.argv[1:]

    system_lib = os.path.join(system, "lib")
    system_have = BIONIC | (set(os.listdir(system_lib)) if os.path.isdir(system_lib) else set())
    vendor_have = set()
    pending = []  # (library, file that needs it, that file belongs to the vendor)
    for top in (vendor, system_lib, os.path.join(system, "bin")):
        for root, _, files in os.walk(top):
            for name in files:
                path = os.path.join(root, name)
                libs = needed(path)
                if libs is None:
                    continue
                pending += [(lib, path, top == vendor) for lib in libs]
                if top == vendor:
                    vendor_have.add(name)

    # Vendor libraries only serve the vendor: a name that both sides use must also
    # exist in system/lib.
    listed, missing = {}, {}
    while pending:
        lib, user, is_vendor = pending.pop()
        if lib in system_have or lib in listed or (is_vendor and lib in vendor_have):
            continue
        path = next((p for p in (os.path.join(d, lib) for d in stock) if os.path.lexists(p)), None)
        if path is None:
            missing.setdefault(lib, os.path.basename(user))
            continue
        listed[lib] = path
        pending += [(n, path, False) for n in needed(path) or []]

    for lib in sorted(listed):
        print(listed[lib])
    for lib in sorted(missing):
        print(f"{lib} (needed by {missing[lib]})", file=sys.stderr)


if __name__ == "__main__":
    main()
