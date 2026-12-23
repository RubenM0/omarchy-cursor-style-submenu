"""Paths, name rules and safe file changes shared by the cursor-style commands."""

import fcntl
import os
import subprocess
import tempfile
from contextlib import contextmanager
from pathlib import Path

ICONS = Path.home() / ".local/share/icons"
ROOTS = (ICONS, Path.home() / ".icons", Path("/usr/share/icons"))
SCALED_PREFIX = "cursor-style-scaled-"
SOURCE_KEY = "X-Cursor-Style-Source="
STAGING_PREFIX = ".cursor-style-"
IMAGE_TYPE = 0xFFFD0002


def config_dir():
    return Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")


def state_dir():
    return Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")


def usable_name(name):
    return bool(name) and name.isprintable() and not name.startswith((".", "-")) and "/" not in name and ".." not in name


def printable(text):
    return "".join(character if character.isprintable() else "?" for character in text)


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


def exchange(first, second):
    subprocess.run(["mv", "--exchange", "--no-target-directory", "--", first, second], check=True)


@contextmanager
def cursor_lock():
    path = state_dir() / "cursor-style/lock"
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w") as file:
        fcntl.flock(file, fcntl.LOCK_EX)
        yield
