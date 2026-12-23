"""Paths, name rules and safe file changes shared by the cursor-style commands."""

import fcntl
import os
import struct
import subprocess
import tempfile
from contextlib import contextmanager
from pathlib import Path
from typing import NamedTuple

ICONS = Path.home() / ".local/share/icons"
ROOTS = (ICONS, Path.home() / ".icons", Path("/usr/share/icons"))
SCALED_PREFIX = "cursor-style-scaled-"
SOURCE_KEY = "X-Cursor-Style-Source="
STAGING = ".cursor-style-staging"
IMAGE_TYPE = 0xFFFD0002
MAX_DIMENSION = 2048
MAX_THEME_BYTES = 512 * 1024 * 1024
PICTURE_OVERHEAD = 1024


class PictureBudget:
    def __init__(self):
        self.remaining = MAX_THEME_BYTES

    def spend(self, count):
        self.remaining -= count
        if self.remaining < 0:
            raise ValueError("its pictures are too large")

    def spend_picture(self, width, height):
        if max(width, height) > MAX_DIMENSION:
            raise ValueError("its pictures are too large")
        self.spend(width * height * 4)


class Image(NamedTuple):
    size: int
    width: int
    height: int
    hot_x: int
    hot_y: int
    delay: int
    pixels: bytes


def read_cursor(path, budget):
    with path.open("rb") as file:
        start = file.read(16)
        if start[:4] != b"Xcur":
            return None
        header, _version, count = struct.unpack_from("<3I", start, 4)
        if count * 12 > path.stat().st_size:
            raise ValueError(f"{path.name} is cut short")
        budget.spend(count * PICTURE_OVERHEAD)
        file.seek(header)
        images = [
            read_image(file, path.name, size, position, budget)
            for kind, size, position in struct.iter_unpack("<3I", file.read(count * 12))
            if kind == IMAGE_TYPE
        ]
    if not images:
        raise ValueError(f"{path.name} has no images")
    return images


def read_image(file, name, size, position, budget):
    file.seek(position)
    _header, kind, chunk_size, _version, width, height, hot_x, hot_y, delay = struct.unpack("<9I", file.read(36))
    if kind != IMAGE_TYPE or chunk_size != size:
        raise ValueError(f"{name} is damaged")
    if not (size and width and height) or hot_x > width or hot_y > height:
        raise ValueError(f"{name} has an invalid picture")
    budget.spend_picture(width, height)
    pixels = file.read(width * height * 4)
    if len(pixels) != width * height * 4:
        raise ValueError(f"{name} is cut short")
    return Image(size, width, height, hot_x, hot_y, delay, pixels)


def config_dir():
    return Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")


def state_dir():
    return Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")


def usable_name(name):
    return bool(name) and name.isprintable() and not name.startswith((".", "-")) and "/" not in name and ".." not in name


def printable(text):
    return "".join(character if character.isprintable() else "?" for character in text)


def display_path(path):
    home = Path.home()
    return printable(f"~/{path.relative_to(home)}" if path.is_relative_to(home) else str(path))


def removable_cursors():
    """Return the folders of each cursor theme that belongs to this user."""
    found = {}
    roots = []
    for root in ROOTS[:2]:
        if not root.is_dir() or any(root.samefile(other) for other in roots):
            continue
        roots.append(root)
        for theme in root.iterdir():
            name = theme.name
            if usable_name(name) and name != "default" and not name.startswith(SCALED_PREFIX) and (theme / "cursors").is_dir():
                found.setdefault(name, []).append(theme)
    return found


def read_text(path):
    try:
        with open(path, encoding="utf-8", errors="surrogateescape", newline="") as file:
            return file.read()
    except FileNotFoundError:
        return ""


def write_text(path, text):
    """Replace a file in one step, following a symlink to the file it names."""
    path = Path(os.path.realpath(path))
    if path.exists() and read_text(path) == text:
        return False
    path.parent.mkdir(parents=True, exist_ok=True)
    mode = path.stat().st_mode & 0o7777 if path.exists() else 0o644
    descriptor, temporary = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        with open(descriptor, "w", encoding="utf-8", errors="surrogateescape", newline="") as file:
            file.write(text)
            os.fchmod(file.fileno(), mode)
        os.replace(temporary, path)
    except BaseException:
        os.unlink(temporary)
        raise
    return True


def write_all(texts):
    """Write several files, putting the earlier ones back if one fails."""
    before = {}
    try:
        for link, text in texts.items():
            path = Path(os.path.realpath(link))
            before.setdefault(path, read_text(path) if path.exists() else None)
            write_text(path, text)
    except BaseException:
        for path, original in before.items():
            if original is None:
                path.unlink(missing_ok=True)
            else:
                write_text(path, original)
        raise


def staging_folder(root=ICONS):
    parent = root / STAGING
    parent.mkdir(parents=True, exist_ok=True)
    folder = Path(tempfile.mkdtemp(dir=parent))
    folder.chmod(0o755)
    return folder


def exchange(first, second):
    subprocess.run(["mv", "--exchange", "--no-target-directory", "--", first, second], check=True)


@contextmanager
def cursor_lock():
    path = state_dir() / "cursor-style/lock"
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a") as file:
        fcntl.flock(file, fcntl.LOCK_EX)
        yield
