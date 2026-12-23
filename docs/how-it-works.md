# How it works

A short rundown of each feature and the files that do the job. The reasons behind them are in [design-decisions.md](design-decisions.md).

## Switching

Picking a theme changes the cursor in Hyprland straight away and saves the choice for GTK apps, XWayland apps and apps you open later. If anything can't be saved, or Hyprland refuses the cursor, the previous one is kept. **Omarchy default** does the same with the stock cursor at size 24.

**Files:** `bin/cursor-style-set` runs the switch, `bin/cursor-style-save` writes the settings files.

## Resizing

Pick a size from the list, or **Custom…** to type one from 8 to 128. Cursor themes contain pictures at fixed sizes, and Hyprland shows the nearest one. If a theme doesn't have the size you pick, a scaled copy called `cursor-style-scaled-<theme>-<size>` is made next to your themes and used instead. It also gets larger pictures for high-resolution monitors. The original theme isn't changed, and only the copy in use is kept. If a theme can't be scaled, it is used as it is and the terminal says why.

**Files:** `bin/cursor-style-scale` makes the copy, `bin/cursor-style-set` reads the typed size, asks for the copy, applies it and deletes the old one.

## Pointer speed

Speed sets Hyprland's pointer sensitivity from -1 to 1. It is saved as a marked block in `~/.config/hypr/input.lua`. Choosing 0 removes the block, so any speed you set yourself applies again. If Hyprland reports a new config error, the file is put back.

**Files:** `bin/cursor-style-set` checks and applies the speed, `bin/cursor-style-save` edits the block.

## Installing a cursor

You give it a store page, a direct `https` link or an archive on your computer. For a store page it asks the store which files there are, lets you choose if there are several, and checks the download against the store's checksum when there is one. The archive is unpacked in a temporary folder with limits on size and number of files. Only working cursor files are copied to `~/.local/share/icons/<theme>`, and nothing in the archive is run. It asks before replacing a theme, prints the folder it used, then switches to the new cursor.

**Files:** `bin/cursor-style-install`.

## Removing a cursor

Omarchy's picker lists the cursors in your own folders. The one you pick is moved out of the way, the cursor is switched to the default if it was in use, and only then is it deleted. If something fails before that point, it is put back. The message says which folder was removed.

**Files:** `bin/cursor-style-remove`.

## The menu

The menu is built from the themes found in `~/.local/share/icons`, `~/.icons` and `/usr/share/icons`. Three or more themes that start with the same word share a submenu, and a submenu with more than 12 themes is split again. The rows are merged into Omarchy's own menu file, and your other rows and comments are kept. Installing, removing and switching update it for you. After changing themes by hand, run `cursor-menu reload`.

**Files:** `bin/cursor-style-menu` finds and groups the themes and writes the rows, `bin/cursor-menu` runs it and refreshes the open menu.

## Keeping the choice

- **After login:** Hyprland's settings are saved in a file that Omarchy loads at startup.
- **For newly opened apps:** Omarchy opens apps through a login shell. A small block in your login profile reads the saved cursor each time.

An app that is already open can keep its old cursor until you restart it.

**Files:** `bin/cursor-style-save` writes both, `install.sh` adds the block to your login profile.

## Setting it up

`install.sh` copies the commands to `~/.local/bin`, removes the old `omarchy-cursor-*` versions if they came from this project, adds the login profile block with a backup, and builds the menu.

**Files:** `install.sh`.

## Shared by all of them

- **One change at a time:** switching, installing and removing share a lock, so two changes can't mix.
- **Work folder:** unfinished files stay in `.cursor-style-staging` inside your icons folder. The next switch clears anything left there.
- **Safe writes:** settings files are replaced in one step, and linked dotfiles stay links.

**Files:** `bin/cursor_style_common.py` holds the shared paths, name rules, cursor file checks and safe writes.

## Tests

`tests/run.sh` runs every `tests/test-*.sh` file at the same time. Each one uses a temporary home folder and stand-ins for the desktop commands, so your real cursor and settings aren't touched.

| To check | Run |
|---|---|
| Switching and the login profile | `tests/test-switching.sh` |
| Saving settings, speed, overlapping switches | `tests/test-safe-writes.sh` |
| Resizing | `tests/test-scaling.sh` |
| Typing a size | `tests/test-switching.sh` |
| Grouping themes | `tests/test-grouping.sh` |
| The menu file | `tests/test-menu-file.sh` |
| `install.sh` and upgrades | `tests/test-install-script.sh` |
| Installing cursors | `tests/test-install-choices.sh`, `tests/test-install-refusals.sh`, `tests/test-install-failures.sh`, `tests/test-install-store.sh` |
| Unpacking archives | `tests/test-archive-tar.sh`, `tests/test-archive-zip.sh` |
| Removing cursors | `tests/test-remove.sh` |

`tests/common.sh` and `tests/install-common.sh` hold the stand-ins. `tests/xcursor.py` and `tests/archives.py` make the sample cursors and archives, and `tests/menu_paths.py` lists the menu as you would browse it.
