"""Build archives for the install tests: archives.py KIND OUTPUT"""

import gzip
import io
import os
import stat
import struct
import sys
import tarfile
import tempfile
import subprocess
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))


def cursor_bytes():
    with tempfile.TemporaryDirectory() as folder:
        theme = os.path.join(folder, "t")
        subprocess.run([sys.executable, os.path.join(HERE, "xcursor.py"), "make", theme, "24,48"], check=True)
        with open(os.path.join(theme, "cursors/left_ptr"), "rb") as file:
            return file.read()


CURSOR = cursor_bytes()


def with_hotspot(data, hot_x):
    data = bytearray(data)
    for index in range(struct.unpack_from("<I", data, 12)[0]):
        struct.pack_into("<I", data, struct.unpack_from("<I", data, 24 + 12 * index)[0] + 24, hot_x)
    return bytes(data)


def theme(name):
    return [
        (f"{name}/index.theme", b"[Icon Theme]\nName=Test\n", None),
        (f"{name}/cursors/left_ptr", CURSOR, None),
        (f"{name}/cursors/arrow", b"", "left_ptr"),
    ]


KINDS = {
    "one": theme("Fresh Cursor"),
    "two": theme("Pack/Light") + theme("Pack/Dark"),
    "bare": [("cursors/left_ptr", CURSOR, None)],
    "none": [("readme.txt", b"hello", None)],
    "fake": [("Fake/cursors/left_ptr", b"#!/bin/sh\n", None)],
    "traversal": theme("Evil") + [("../../escaped", b"x", None)],
    "absolute-link": theme("Linked") + [("Linked/cursors/secret", b"", "/etc/passwd")],
    "climbing-link": theme("Linked") + [("Linked/cursors/secret", b"", "../../outside.txt"), ("outside.txt", b"private", None)],
    "through-link": [("Evil/cursors", b"", "/tmp"), ("Evil/cursors/left_ptr", CURSOR, None)],
    "header-only": [("Seed/cursors/left_ptr", b"Xcur", None)],
    "bad-hotspot": [("Seed/cursors/left_ptr", with_hotspot(CURSOR, 100), None)],
    "bad-name": [("Seed/cursors/left_ptr\t", CURSOR, None)],
    "partly-damaged": [("Partly/cursors/left_ptr", CURSOR, None), ("Partly/cursors/watch", CURSOR[:-9], None)],
    "cut-short": [("Cut/cursors/left_ptr", CURSOR, None), ("Cut/cursors/watch", CURSOR, None)],
    "reserved": theme("hicolor"),
    "scaled-name": theme("cursor-style-scaled-X-24"),
    "dash": theme("-rf"),
    "newline": theme("a\nb"),
    "escape-code": theme("Fresh Cursor") + [("Fresh Cursor/cursors/\x1b]0;x\x07", CURSOR, None)],
    "extra": theme("Fresh Cursor") + [("Fresh Cursor/run.sh", b"touch $HOME/ran", None), ("Fresh Cursor/cursors/nested/x", b"x", None)],
    "many": theme("Many") + [(f"Many/junk/{number}", b"", None) for number in range(20001)],
}


def write_tar(path, entries):
    with tarfile.open(path, "w:gz" if path.endswith("gz") else "w") as archive:
        for name, data, link in entries:
            info = tarfile.TarInfo(name)
            info.size = len(data)
            if link:
                info.type, info.linkname = tarfile.SYMTYPE, link
            archive.addfile(info, io.BytesIO(data))


def write_zip(path, entries):
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as archive:
        for name, data, link in entries:
            info = zipfile.ZipInfo(name)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = ((stat.S_IFLNK if link else stat.S_IFREG) | 0o644) << 16
            archive.writestr(info, link.encode() if link else data)


def write_hidden_bomb(path, kind):
    with gzip.open(path, "wb", compresslevel=1) as file:
        info = tarfile.TarInfo("hidden")
        info.type, info.size = kind, 1200 * 1024 * 1024
        file.write(info.tobuf(tarfile.GNU_FORMAT))
        for _ in range(1200):
            file.write(bytes(1024 * 1024))


def write_bomb(path):
    with tarfile.open(path, "w:gz", compresslevel=1) as archive:
        for name, data, link in theme("Bomb"):
            info = tarfile.TarInfo(name)
            info.size = len(data)
            if link:
                info.type, info.linkname = tarfile.SYMTYPE, link
            archive.addfile(info, io.BytesIO(data))
        info = tarfile.TarInfo("Bomb/big")
        info.size = 1100 * 1024 * 1024
        with open("/dev/zero", "rb") as zeros:
            archive.addfile(info, zeros)


kind, output = sys.argv[1:]
if kind == "first-member-end":
    with tarfile.open(output) as archive:
        print(archive.getmembers()[1].offset)
elif kind == "bomb":
    write_bomb(output)
elif kind == "skipped-bomb":
    write_hidden_bomb(output, b"Z")
elif kind == "header-bomb":
    write_hidden_bomb(output, tarfile.GNUTYPE_LONGNAME)
elif output.endswith(".zip"):
    write_zip(output, KINDS[kind])
else:
    write_tar(output, KINDS[kind])
