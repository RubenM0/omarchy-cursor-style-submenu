# Documentation

For anyone who wants to understand, fix or change this plugin, and for coding agents working on it.

| To find out | Read |
|---|---|
| What each feature does and which files do it | [How it works](how-it-works.md) |
| Why it was built this way | [Design decisions](design-decisions.md) |
| What has gone wrong before, and the known limits | [Bug log](bug-log.md) |
| How to install and use it | [The main README](../README.md) |

## Something is wrong

Find what you see, run the check, then look at the file. The bug numbers are earlier problems of the same kind.

| What you see | Check | Likely reason | Look at |
|---|---|---|---|
| A theme isn't in the menu | `cursor-menu reload` | It was added by hand, or its folder has no `cursors/` inside | `bin/cursor-style-menu` |
| There is no Cursor Style row at all | `cursor-menu reload` | If it says the menu file could not be read, there is a mistake in `~/.config/omarchy/extensions/omarchy-menu.jsonc`, such as a missing comma | `bin/cursor-style-menu`, BUG-042 |
| Picking a theme does nothing | `cursor-style-set "<theme>"` in a terminal | The message says what failed | `bin/cursor-style-set` |
| The size doesn't change | `cursor-style-scale "<theme>" <size>` | The theme can't be scaled, and the message says why | `bin/cursor-style-scale`, BUG-021 |
| New apps have the old cursor | `cat ~/.local/state/cursor-style/env` | If the file is right, the login profile block is missing. Run `./install.sh` again | `bin/cursor-style-save`, BUG-049 |
| An open app has the old cursor | Restart the app | Apps load the cursor when they start | [Known limits](bug-log.md#known-limits) |
| The cursor is back to normal after login | `cat ~/.local/state/omarchy/toggles/hypr/cursor.lua` | The file is missing, or something loaded later sets the cursor again | `bin/cursor-style-save` |
| The speed doesn't change | `cursor-style-speed`, then `hyprctl configerrors` | Another setting in `~/.config/hypr` comes later, or the config has an error | `bin/cursor-style-set` |
| "Another cursor change is still running" | Wait a moment and try again | A switch, install or removal hasn't finished | `bin/cursor-style-set`, BUG-003 |
| A download won't install | `cursor-style-install "<link or file>"` in a terminal | The message says what was refused | `bin/cursor-style-install` |
| A cursor can't be removed | `cursor-style-remove "<theme>"` in a terminal | It is a system cursor, or its folder can't be changed | `bin/cursor-style-remove` |

## Fixing or changing something

1. Read the feature's entry in [How it works](how-it-works.md) to find its files.
2. Search the [bug log](bug-log.md) for the same file. An earlier fix may explain why the code looks as it does.
3. Check [Design decisions](design-decisions.md) before undoing something that looks odd.
4. Add a check that fails in the matching `tests/test-*.sh` file, then fix the code.
5. Run `tests/run.sh`. It uses a temporary home folder, so it won't change your cursor.
6. Run `./install.sh` to use your version. The menu runs the copies in `~/.local/bin`, not the ones in this folder.
7. Add the bug to the bug log.

When trying commands by hand, remember that they change your real cursor.

## Files on your system

| File or folder | What it is |
|---|---|
| `~/.local/bin/cursor-menu`, `~/.local/bin/cursor-style-*`, `~/.local/bin/cursor_style_common.py` | The commands |
| `~/.config/omarchy/extensions/omarchy-menu.jsonc` | Omarchy's menu file, where the cursor rows are added |
| `~/.local/state/omarchy/toggles/hypr/cursor.lua` | The cursor Hyprland loads at login |
| `~/.local/state/cursor-style/env` | The cursor new apps get |
| `~/.local/state/cursor-style/lock` | Stops two changes running at once |
| `~/.bash_profile`, `~/.bash_login` or `~/.profile` | Has a block marked `cursor-style`. The original is saved next to it, ending in `.cursor-style.bak` |
| `~/.config/gtk-3.0/settings.ini`, `~/.config/gtk-4.0/settings.ini` | The cursor lines for GTK apps |
| `~/.icons/default/index.theme` | The cursor for XWayland apps |
| `~/.config/hypr/input.lua` | Has a marked block if you changed the speed |
| `~/.local/share/icons/<theme>` | Cursors you installed |
| `~/.local/share/icons/cursor-style-scaled-*` | The scaled copy in use, if there is one |
| `.cursor-style-staging` in your icons folders | Unfinished work, cleared by the next switch |

If you set `XDG_CONFIG_HOME` or `XDG_STATE_HOME`, those folders are used instead of `~/.config` and `~/.local/state`.

## Removing the plugin

There is no uninstall command. To do it by hand:

1. Go back to Omarchy's cursor and speed:

   ```bash
   cursor-style-set --speed 0
   cursor-style-set --default
   ```

2. Delete the saved choice and the commands:

   ```bash
   rm ~/.local/state/omarchy/toggles/hypr/cursor.lua
   rm -r ~/.local/state/cursor-style
   rm ~/.local/bin/cursor-menu ~/.local/bin/cursor-style-* ~/.local/bin/cursor_style_common.py
   ```

3. In your login profile, delete everything from `# >>> cursor-style >>>` to `# <<< cursor-style <<<`.
4. In `~/.config/omarchy/extensions/omarchy-menu.jsonc`, delete the rows whose names start with `appearance.cursor`, and the rows `install.style.cursor` and `remove.cursor`. Then run `omarchy menu refresh`.
5. Log out and back in.

Your installed cursors stay in `~/.local/share/icons`.
