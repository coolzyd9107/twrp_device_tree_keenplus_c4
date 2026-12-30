#!/usr/bin/env python3
# Patch C4 stock 4.19.191 Image.gz:
#   sel_read_enforce @ VA 0xffffff80083ddabc (foff 0x35dabc):
#     0x2a1f03e3 (mov w3, wzr) -> 0x52800023 (mov w3, #1)
# Reports /sys/fs/selinux/enforce == 1 so user-build GSIs (e.g. PixelOS 17) and TWRP
# skip security_setenforce(1) (which returns -EINVAL because CONFIG_SECURITY_SELINUX_DEVELOP=n),
# while avc_denied stays hardcoded permissive (0) for Android 12 MTK vendor HALs.
import gzip, struct, sys, zlib

src, dst = sys.argv[1], sys.argv[2]
raw = open(src, "rb").read()
img = bytearray(zlib.decompressobj(16 + zlib.MAX_WBITS).decompress(raw))
off = 0x35dabc
orig = struct.unpack_from("<I", img, off)[0]
assert orig == 0x2a1f03e3, f"Unexpected insn at {hex(off)}: {hex(orig)}"
struct.pack_into("<I", img, off, 0x52800023)
gz = gzip.compress(bytes(img), compresslevel=9, mtime=0)
open(dst, "wb").write(gz)
print(f"Patched {src} ({len(raw)} B) -> {dst} ({len(gz)} B)")
