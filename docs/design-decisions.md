# Design decisions

Why the plugin is built the way it is. Each entry gives the choice, the reason, what else was possible and the downside.

## Switching and saving

### Save the choice in a state file, not in `hyprland.lua`

Hyprland's cursor settings go in `~/.local/state/omarchy/toggles/hypr/cursor.lua`.

- **Why:** Omarchy sets the cursor size to 24 at startup and loads the files in that folder afterwards, so the saved size wins. Your own `hyprland.lua` stays yours.
- **Instead of:** editing lines in `hyprland.lua`, which older versions did.
- **Downside:** that folder is meant for Omarchy's own toggles. If Omarchy stops loading every file in it, this file has to move.

### Give new apps the cursor through the login profile

`install.sh` adds a marked block to your login profile, which reads the saved cursor.

- **Why:** Omarchy opens apps through a login shell, so they get the current cursor without anything being restarted.
- **Instead of:** restarting the Omarchy shell after every switch. That blocked the menu for about three seconds and left a frozen pointer on screen.
- **Downside:** it changes a personal file. The block is marked, and the original is backed up.

### Turn Hyprcursor off

- **Why:** the menu lists XCursor themes, the format most cursor themes use. With Hyprland's own format turned off, Hyprland uses the theme and size you picked.
- **Downside:** a theme's Hyprcursor version isn't used, even when it has one.

### Go back when something fails

Settings are saved before the cursor changes on screen. If saving fails, or Hyprland refuses the cursor, the previous choice is saved again.

- **Why:** otherwise the screen, your apps and the next login could each have a different cursor.
- **Downside:** more code than writing each file and hoping.

### Use one lock for every change

- **Why:** two switches at once could delete the cursor that was in use. Switching, installing and removing now wait for each other.
- **Downside:** a switch gives up after 30 seconds if another change is still running.

## Resizing

### Make a scaled copy and leave the original alone

- **Why:** Hyprland doesn't enlarge XCursor pictures, so a theme with only 32 pixel pictures stayed at 32.
- **Instead of:** changing the theme itself, or offering only the sizes each theme has. The second was tried and made the size list different for every theme.
- **Downside:** copies use disk space. The largest one measured was 105 MB, so only the one in use is kept.

### Rebuild the copy every time

- **Why:** an old copy could belong to an earlier version of the theme or lack pictures for a new monitor.
- **Downside:** each switch to a scaled size does the work again.

### Keep whole multiples sharp and smooth the rest

Going from 32 to 64 repeats each pixel. Other sizes are smoothed with ImageMagick.

- **Why:** pixel art stays crisp, and in-between sizes don't look jagged.
- **Downside:** in-between sizes are slightly soft.

### Mark our own copies

A scaled copy has an `X-Cursor-Style-Source` line in its `index.theme`, and clean-up only deletes folders with that line.

- **Why:** a name alone isn't proof. Someone could have their own folder with a similar name.

### Limit typed sizes to 8 to 128

- **Why:** a scaled copy of an animated theme gets very large beyond that. The terminal command has no limit, for anyone who needs one.
- **How it asks:** Omarchy's own input box opens before the lock is taken, so leaving it open doesn't block other cursor changes.

## Installing

### Accept a link or a file, like Omarchy's web app setup

- **Why:** it matches something Omarchy users already know and works with any cursor.
- **Instead of:** a built-in catalogue, which someone would have to keep up to date.
- **Downside:** you have to find the cursor yourself first.

### Copy only cursor files and run nothing

- **Why:** archives come from strangers. Scripts, other icons and links that lead outside the archive are left out.
- **Downside:** a theme's other icons aren't installed.

### Check everything before replacing anything

Downloads must use `https`. The whole archive is read, and each cursor file is checked, before an installed theme is touched. The new cursors are then swapped in as one step.

- **Why:** a damaged or half-finished download must not replace a working cursor.

### Set limits

Downloads stop at 100 MB. Archives stop at 1 GB or 20,000 files once unpacked. Pictures stop at 2048 pixels a side, and a theme at 512 MB of pictures.

- **Why:** a small file can unpack into something that fills the memory or the disk.
- **Downside:** a very large but honest theme is refused, or used without scaling.

## Removing

### No confirmation and no undo

- **Why:** Omarchy removes themes and icons this way, and this should feel the same.
- **Downside:** a wrong pick means installing the cursor again.

### Move first, delete last

The theme is moved to the work folder, the cursor is switched if needed, and only then is anything deleted.

- **Why:** moving can be undone and deleting can't. If the switch fails, the theme goes back where it was.

### Remove the Hyprcursor version too

If a theme has a `hyprcursors` folder, it goes with the rest.

- **Why:** it is the same cursor in another format, so keeping it would leave half a cursor behind.
- **Exception:** if the folder also holds other icons, only `cursors/` is removed.

### Never remove system cursors

Only `~/.local/share/icons` and `~/.icons` are offered.

- **Why:** `/usr/share/icons` belongs to the package manager.

## The menu

### Put it under Appearance

- **Why:** Omarchy 4.6 uses **Appearance**. It has no separate Style menu, so rows placed there couldn't be reached.

### Edit the menu file and leave the rest alone

- **Why:** the file also holds your own rows and comments. If it can't be read, nothing is written.
- **Instead of:** editing line by line, which broke menus with a different layout.

### Group packs by name

Three or more themes that start with the same word share a submenu. Up to 12 stay in one list, and larger packs are split again.

- **Why:** a pack can hold dozens of cursors, and this works for any pack without changes to the code.
- **Instead of:** a list of known packs, which only worked for Retrosmart.
- **Downside:** unrelated themes that share a first word, such as "The Dot", "The One" and "The Best", are grouped too. Retrosmart cursors are one click further away than before.

## The project

### Use `cursor-style-*` for the command names

- **Why:** Omarchy's own commands start with `omarchy-`, and [its open pull request for a cursor picker](https://github.com/omacom/omarchy/pull/9539) uses `omarchy-cursor-set` and `omarchy-cursor-current`.
- **Exception:** the markers around the speed block in `input.lua` still say `omarchy-cursor-set`. Renaming them would leave people who upgrade with two blocks.

### Add no dependencies

It uses Bash, Python's standard library and tools that come with Omarchy, such as `curl`, `gum`, `jq` and ImageMagick.

- **Downside:** it needs a recent system. Installing cursors needs Python 3.14 or newer, and replacing a folder needs GNU coreutils 9.5 or newer. Omarchy 4.6 has both.

### Work alongside Omarchy's own plans

The open pull request adds a cursor picker with previews. This project covers resizing, pointer speed, and installing from any link or archive.

- **Downside:** both set the cursor at login, so use one or the other if it ships.
