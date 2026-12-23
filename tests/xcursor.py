import os
import struct
import sys

IMAGE = 0xFFFD0002


def write(path, sizes, frames):
    images = [(size, frame) for size in sizes for frame in range(frames)]
    toc, body, position = b"", b"", 16 + 12 * len(images)
    for size, frame in images:
        pixels = b"".join(
            bytes((x % 200, y % 200, frame, 255)) for y in range(size) for x in range(size)
        )
        chunk = struct.pack("<9I", 36, IMAGE, size, 1, size, size, size // 4, size // 8, 40 + frame) + pixels
        toc += struct.pack("<3I", IMAGE, size, position + len(body))
        body += chunk
    with open(path, "wb") as file:
        file.write(struct.pack("<4sIII", b"Xcur", 16, 0x10000, len(images)) + toc + body)


def describe(path):
    with open(path, "rb") as file:
        data = file.read()
    for index in range(struct.unpack_from("<I", data, 12)[0]):
        _, size, position = struct.unpack_from("<3I", data, 16 + 12 * index)
        width, height, hot_x, hot_y, delay = struct.unpack_from("<5I", data, position + 16)
        assert len(data) >= position + 36 + width * height * 4
        print(f"{size}:{width}x{height}@{hot_x},{hot_y}/{delay}")


def mislabel(path, size):
    with open(path, "r+b") as file:
        data = bytearray(file.read())
        for index in range(struct.unpack_from("<I", data, 12)[0]):
            struct.pack_into("<I", data, 16 + 12 * index + 4, size)
            struct.pack_into("<I", data, struct.unpack_from("<I", data, 16 + 12 * index + 8)[0] + 8, size)
        file.seek(0)
        file.write(data)


def repeat_entries(path, count):
    with open(path, "rb") as file:
        data = file.read()
    _, size, position = struct.unpack_from("<3I", data, 16)
    entry = struct.pack("<3I", IMAGE, size, 16 + 12 * count)
    with open(path, "wb") as file:
        file.write(struct.pack("<4sIII", b"Xcur", 16, 0x10000, count) + entry * count + data[position:])


if sys.argv[1] == "mislabel":
    mislabel(sys.argv[2], int(sys.argv[3]))
elif sys.argv[1] == "repeat":
    repeat_entries(sys.argv[2], int(sys.argv[3]))
elif sys.argv[1] == "make":
    cursors = os.path.join(sys.argv[2], "cursors")
    os.makedirs(cursors)
    write(os.path.join(cursors, "left_ptr"), [int(size) for size in sys.argv[3].split(",")], 2)
    os.symlink("left_ptr", os.path.join(cursors, "arrow"))
else:
    describe(sys.argv[2])
