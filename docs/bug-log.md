# Bug log

Bugs found while building the plugin, what caused them and how they were fixed. If something looks wrong on your system, start with [the troubleshooting table](README.md#something-is-wrong).

There are 80 entries: 74 fixed, 1 partly fixed and 5 left on purpose.

**How each bug was found:**

- **Daily use:** noticed while using the plugin.
- **Own testing:** found while building or trying a feature.
- **Security check:** found by checking the code for security problems.
- **Git history:** fixed before this log existed, and described from the commit.
- **Review 1 to 5:** five rounds of someone trying to break the code in a throwaway copy, with a test for every problem. The first three covered switching, resizing, the menu and installing. The fourth covered removing, and the fifth covered grouping and typed sizes. They reported 63 problems. Two of those were the same bug, so they share an entry.

Many of the review bugs need unusual conditions, such as a full disk or a hostile archive. The fixes made after reviews 4 and 5 have tests but haven't had another review.

**Test** names the file in `tests/` and the check to look for. A `$` in a check's name stands for the case being tested.

## Contents

- [Switching and saving the choice](#switching-and-saving-the-choice) (15)
- [Pointer speed](#pointer-speed) (5)
- [Resizing](#resizing) (16)
- [The menu file](#the-menu-file) (9)
- [Setting up and upgrading](#setting-up-and-upgrading) (4)
- [Installing cursors](#installing-cursors) (14)
- [Removing cursors](#removing-cursors) (10)
- [Grouping and typed sizes](#grouping-and-typed-sizes) (7)
- [Known limits](#known-limits)

## Switching and saving the choice

Code: `bin/cursor-style-set`, `bin/cursor-style-save`

### BUG-001: The menu was slow to open after a switch

- **Problem:** The Omarchy menu took about three seconds to come back.
- **Cause:** Every switch restarted the whole Omarchy shell so that new apps would get the cursor.
- **Fix:** Nothing is restarted. A block in the login profile gives new apps the saved cursor.
- **Test:** `test-switching.sh`, “switching does not restart the shell”
- **Found by:** Daily use
- **Status:** Fixed

### BUG-002: The old pointer stayed on screen for a moment

- **Problem:** After switching and moving the mouse, a copy of the old pointer was left behind.
- **Cause:** Omarchy shows a still picture of the screen while its shell restarts, and the pointer was in that picture.
- **Fix:** Fixed by the same change: the shell is no longer restarted.
- **Test:** `test-switching.sh`, “switching does not restart the shell”
- **Found by:** Daily use
- **Status:** Fixed

### BUG-003: Two switches at once could delete the cursor in use

- **Problem:** The saved theme pointed to a folder that no longer existed.
- **Cause:** Each switch cleaned up scaled copies without knowing about the other.
- **Fix:** Every change takes the same lock, so they run one after another.
- **Test:** `test-safe-writes.sh`, “overlapping switches keep the theme in use”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-004: A line break in a theme name could add settings

- **Problem:** Extra lines ended up in the GTK settings, and the Hyprland file became invalid.
- **Cause:** Theme names were written to settings files unchecked.
- **Fix:** Names with control characters are refused.
- **Test:** `test-safe-writes.sh`, “a name with a line break is refused”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-005: Theme names with an apostrophe were misread

- **Problem:** The current theme was reported with the wrong name.
- **Cause:** `gsettings` changes its quoting when a name contains an apostrophe, and only one style was understood.
- **Fix:** Both styles are read.
- **Test:** `test-safe-writes.sh`, “a name with quotes is read back”
- **Found by:** Own testing
- **Status:** Fixed

### BUG-006: GTK misread backslashes in theme names

- **Problem:** GTK looked for a different theme from the one picked.
- **Cause:** GTK treats a backslash in its settings file as the start of a special character.
- **Fix:** Backslashes are doubled in the GTK files.
- **Test:** none in the project
- **Found by:** Review 1
- **Status:** Fixed

### BUG-007: A missing system tool stopped a switch halfway

- **Problem:** Settings said 48 while new apps still got 24.
- **Cause:** The switch ended when `dbus-update-activation-environment` failed.
- **Fix:** It prints a warning and carries on.
- **Test:** `test-safe-writes.sh`, “a missing D-Bus tool does not stop the switch”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-008: A failed save left a mix of two cursors

- **Problem:** The screen and the next login used different themes.
- **Cause:** The live cursor changed before the settings files were saved.
- **Fix:** Files are saved first, and earlier ones are put back if a later one fails.
- **Test:** `test-safe-writes.sh`, “a failed save undoes the files already written”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-009: Undoing a failed save mishandled linked GTK files

- **Problem:** The failed theme stayed in place, or the link was deleted.
- **Cause:** Two links to one file were treated as two separate files.
- **Fix:** Links are followed to the real file, and each file is restored once.
- **Test:** `test-safe-writes.sh`, “a failed save restores GTK settings shared through a link”
- **Found by:** Review 3
- **Status:** Fixed

### BUG-010: A cursor Hyprland refused was still saved

- **Problem:** The old cursor stayed on screen, but the refused one came back at login.
- **Cause:** The choice was saved without checking Hyprland’s answer.
- **Fix:** The previous choice is saved again.
- **Test:** `test-safe-writes.sh`, “a switch Hyprland rejects is not saved for login”
- **Found by:** Review 3
- **Status:** Fixed

### BUG-011: A temporary file could overwrite another file

- **Problem:** If a link was waiting at the temporary name, the file it pointed to was overwritten.
- **Cause:** The temporary file for the login settings had a predictable name.
- **Fix:** Temporary files get random names and never follow links.
- **Test:** `test-safe-writes.sh`, “a planted temporary link is not followed”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-012: Taking the lock could empty another file

- **Problem:** If the lock file was a link, the file it pointed to was emptied.
- **Cause:** The lock was opened in a mode that clears the file first.
- **Fix:** It is opened without clearing it.
- **Test:** `test-safe-writes.sh`, “a link in place of the lock does not empty its file”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-013: Cleaning up `hyprland.lua` removed other settings

- **Problem:** A setting on the same line as an old cursor setting disappeared.
- **Cause:** The whole line was deleted if it started with a cursor setting.
- **Fix:** Only lines that hold nothing else are removed.
- **Test:** `test-safe-writes.sh`, “other settings on an old cursor line are kept”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-014: Python could run a file from the current folder

- **Problem:** A file such as `json.py` in the folder you were in could be run by a cursor command.
- **Cause:** Python looks for modules in the current folder in some modes.
- **Fix:** Python runs in isolated mode.
- **Test:** `test-safe-writes.sh`, “Python files in the current folder are not run”
- **Found by:** Security check
- **Status:** Fixed

### BUG-015: Unusual line separators could change GTK settings

- **Problem:** Text inside one setting could be treated as a new line.
- **Cause:** Python’s line splitting accepts more characters than GTK does.
- **Fix:** Files are split only on real line endings.
- **Test:** `test-safe-writes.sh`, “an unusual line separator in settings.ini is kept”
- **Found by:** Security check
- **Status:** Fixed

## Pointer speed

Code: `bin/cursor-style-set`, `bin/cursor-style-save`

### BUG-016: A full disk could cut `input.lua` short

- **Problem:** Part of your Hyprland input settings was lost.
- **Cause:** The file was written over in place.
- **Fix:** A complete new file is written first and then swapped in.
- **Test:** `test-safe-writes.sh`, “a full disk does not cut input.lua short”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-017: Resetting the speed ignored your own setting

- **Problem:** Your own sensitivity was replaced by 0 until the next reload.
- **Cause:** Choosing 0 set the speed to 0 instead of only removing the override.
- **Fix:** The block is removed and Hyprland reloads your own setting.
- **Test:** `test-safe-writes.sh`, “resetting the speed lets the user's own setting apply”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-018: A half-removed speed block could take your settings with it

- **Problem:** Settings after a leftover start marker were deleted.
- **Cause:** Everything after the start marker was treated as part of the block.
- **Fix:** Only a block with both markers is removed.
- **Test:** `test-safe-writes.sh`, “settings after a half-removed speed block are kept”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-019: A stray end marker kept an old speed active

- **Problem:** Choosing 0 didn’t remove the speed.
- **Cause:** The first end marker was used even when it came before the block.
- **Fix:** An end marker only counts after a start marker.
- **Test:** `test-safe-writes.sh`, “a stray end marker does not keep the speed”
- **Found by:** Review 3
- **Status:** Fixed

### BUG-020: Changing the speed needed a folder that might not exist

- **Problem:** The backup could not be made.
- **Cause:** Its path pointed to a fixed folder inside `/tmp`.
- **Fix:** The system’s normal temporary folder is used.
- **Test:** none in the project
- **Found by:** Git history
- **Status:** Fixed

## Resizing

Code: `bin/cursor-style-scale`, `bin/cursor-style-set`

### BUG-021: Some themes would not get bigger

- **Problem:** Sizes above 32 had no effect on `pixelfun3`.
- **Cause:** Most of its cursors only have 32 pixel pictures, and Hyprland doesn’t enlarge them.
- **Fix:** Missing sizes are made in a scaled copy.
- **Test:** `test-scaling.sh`, “a 32 px theme gets exact 64 and 128 px images”
- **Found by:** Daily use
- **Status:** Fixed

### BUG-022: The size you picked was changed to another one

- **Problem:** Picking a size could give you the nearest one in the theme instead.
- **Cause:** The size was rounded to what the theme had.
- **Fix:** The size you pick is kept, and the menu shows the same sizes for every theme.
- **Test:** `test-scaling.sh`, “an in-between size is exact”
- **Found by:** Git history
- **Status:** Fixed

### BUG-023: A stray file stopped a theme from scaling

- **Problem:** Retrosmart themes could not be scaled.
- **Cause:** They have an ordinary picture among their cursor files.
- **Fix:** Files that aren’t cursors are skipped.
- **Test:** `test-scaling.sh`, “a stray file among the cursors does not stop scaling”
- **Found by:** Own testing
- **Status:** Fixed

### BUG-024: Your own folders could be deleted as scaled copies

- **Problem:** A theme whose name began with `cursor-style-scaled-` was deleted on the next switch.
- **Cause:** Clean-up went by the name alone.
- **Fix:** Only folders carrying this project’s mark are deleted.
- **Test:** `test-safe-writes.sh`, “a theme that only looks like a scaled copy is not deleted”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-025: Hidden folders with a similar name could be deleted

- **Problem:** A folder such as `.cursor-style-backup` in your icons folder was deleted on every switch.
- **Cause:** Clean-up matched the start of the name.
- **Fix:** Work files live in one folder, `.cursor-style-staging`, and only that is cleared.
- **Test:** `test-scaling.sh`, “a hidden folder with a similar name is kept”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-026: A sharper monitor kept using small pictures

- **Problem:** After connecting a monitor with a higher scale, its larger pictures were missing.
- **Cause:** An existing scaled copy was reused without checking what was in it.
- **Fix:** The copy is rebuilt each time.
- **Test:** `test-scaling.sh`, “a sharper monitor gets its larger pictures”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-027: Replacing a theme kept its old scaled pictures

- **Problem:** The new version of a theme still showed the old cursor at scaled sizes.
- **Cause:** The old scaled copy was reused.
- **Fix:** The copy is rebuilt each time.
- **Test:** `test-scaling.sh`, “replacing a theme refreshes its scaled copy”
- **Found by:** Own testing
- **Status:** Fixed

### BUG-028: A link could pass as a finished scaled copy

- **Problem:** A theme folder with no cursors in it was applied.
- **Cause:** Anything with the right name was accepted.
- **Fix:** Only a real folder carrying this project’s mark is replaced. Anything else stops the scaling.
- **Test:** `test-scaling.sh`, “a link in place of the scaled copy is refused”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-029: A padded cursor file could use up the memory

- **Problem:** Scaling crashed on a very large file.
- **Cause:** Whole files were read before their size was checked.
- **Fix:** Only the picture data is read, and it counts towards a limit.
- **Test:** `test-scaling.sh`, “a padded file is not read into memory”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-030: Huge pictures could use up the memory

- **Problem:** A small, broken or hostile theme could fill the memory.
- **Cause:** Picture sizes in the file were trusted.
- **Fix:** Pictures over 2048 pixels a side and themes over 512 MB of pictures are refused.
- **Test:** `test-scaling.sh`, “a small file that unpacks to too much data is refused”
- **Found by:** Security check
- **Status:** Fixed

### BUG-031: Millions of tiny pictures got past the memory limit

- **Problem:** A file could still use far more memory than allowed.
- **Cause:** Only the picture data was counted, not the cost of each picture.
- **Fix:** Each listed picture counts towards the limit.
- **Test:** `test-scaling.sh`, “a file listing millions of tiny pictures is refused”
- **Found by:** Security check
- **Status:** Fixed

### BUG-032: Damaged pictures were accepted

- **Problem:** A broken cursor was scaled as if it were fine.
- **Cause:** The header in front of each picture wasn’t checked.
- **Fix:** It has to match the file’s own list of pictures.
- **Test:** `test-scaling.sh`, “a damaged picture is refused”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-033: File names could send codes to the terminal

- **Problem:** A cursor file’s name could change the terminal’s title or colours when shown in an error.
- **Cause:** Names were printed as they were.
- **Fix:** Characters that can’t be printed are replaced with `?`.
- **Test:** `test-scaling.sh`, “file names cannot send control codes to the terminal”
- **Found by:** Security check
- **Status:** Fixed

### BUG-034: One scaling job could delete another’s work

- **Problem:** A scaled copy could fail while another was being made.
- **Cause:** Each job cleared the whole work folder.
- **Fix:** Only a switch clears it, while holding the lock.
- **Test:** none in the project
- **Found by:** Own testing
- **Status:** Fixed

### BUG-035: Interrupted scaling left files behind

- **Problem:** Unfinished files stayed in your icons folder.
- **Cause:** A program that is force-killed can’t tidy up after itself.
- **Fix:** The next switch clears them. Until then they take up space but do no harm.
- **Test:** `test-scaling.sh`, “work left by an interrupted run is removed”
- **Found by:** Review 1 and 2
- **Status:** Partly fixed

### BUG-036: Links in a theme can lead outside it

- **Problem:** Scaling a theme you added by hand can read cursor files from another folder.
- **Cause:** Links between themes are followed.
- **Fix:** Not changed, because real themes share cursors this way. The installer does drop links that lead outside a downloaded archive.
- **Test:** none
- **Found by:** Review 1
- **Status:** Left on purpose

## The menu file

Code: `bin/cursor-style-menu`

### BUG-037: Reinstalling kept old cursor rows

- **Problem:** Running `install.sh` again didn’t bring the rows up to date.
- **Cause:** It left the menu alone if a cursor row was already there.
- **Fix:** All cursor rows are replaced each time.
- **Test:** `test-menu-file.sh`, “rows written over several lines are replaced whole”
- **Found by:** Git history
- **Status:** Fixed

### BUG-038: The Cursor menu could not be reached

- **Problem:** The rows existed but didn’t appear when browsing the menu.
- **Cause:** They were attached to **Style**, which Omarchy 4.6 calls **Appearance**.
- **Fix:** They moved to **Appearance**, and old rows are removed.
- **Test:** `test-install-script.sh`, “Cursor Style sits under Appearance”
- **Found by:** Own testing
- **Status:** Fixed

### BUG-039: Your rows could be deleted with ours

- **Problem:** A personal row on the same line as an old cursor row disappeared.
- **Cause:** The file was edited one line at a time.
- **Fix:** It is edited by its actual structure.
- **Test:** `test-menu-file.sh`, “a row sharing a line with an old cursor row is kept”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-040: Some valid layouts became unreadable

- **Problem:** A row spread over several lines, or a comment at the end, broke the menu.
- **Cause:** The file was edited one line at a time.
- **Fix:** It is edited by its actual structure.
- **Test:** `test-menu-file.sh`, “rows written over several lines are replaced whole”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-041: A menu written on one line kept old commands

- **Problem:** Rows still called commands that the installer had removed.
- **Cause:** Old rows were only found at the start of a line.
- **Fix:** They are found wherever they are.
- **Test:** `test-menu-file.sh`, “a menu on one line is migrated”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-042: A missing comma could cost you a row

- **Problem:** A personal row after the mistake was deleted.
- **Cause:** The file wasn’t checked before editing.
- **Fix:** A file that can’t be read is reported and left alone.
- **Test:** `test-menu-file.sh`, “a menu with a missing comma is left alone”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-043: Menus with an `items` wrapper ignored the cursor rows

- **Problem:** The rows were added where Omarchy didn’t look.
- **Cause:** Omarchy accepts two layouts, and only one was handled.
- **Fix:** Rows go inside `items` when it is there.
- **Test:** `test-menu-file.sh`, “rows go inside an items wrapper”
- **Found by:** Own testing
- **Status:** Fixed

### BUG-044: A linked menu file stopped being a link

- **Problem:** Later changes to your dotfile no longer reached Omarchy.
- **Cause:** The link was replaced by a normal file.
- **Fix:** The file behind the link is updated.
- **Test:** `test-menu-file.sh`, “a linked menu stays a link”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-045: The menu’s temporary file could overwrite another file

- **Problem:** If a link was waiting at the temporary name, the file it pointed to was overwritten.
- **Cause:** The temporary name was predictable.
- **Fix:** It uses the same safe write as the other settings files.
- **Test:** none in the project
- **Found by:** Review 1
- **Status:** Fixed

## Setting up and upgrading

Code: `install.sh`, `bin/cursor-style-save`

### BUG-046: Backups could be lost or written to the wrong file

- **Problem:** A second install could replace the original backup, or overwrite a file it linked to.
- **Cause:** The backup was always written to the same name.
- **Fix:** An existing backup is never touched. A new one gets its own name.
- **Test:** `test-install-script.sh`, “an existing backup is not overwritten”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-047: Upgrading deleted your own commands

- **Problem:** A command of yours with an old `omarchy-cursor-*` name was removed.
- **Cause:** Only the name was checked.
- **Fix:** The contents have to be this project’s too.
- **Test:** `test-install-script.sh`, “someone else's command with an old name is kept”
- **Found by:** Review 1
- **Status:** Fixed

### BUG-048: Upgrading still deleted similar commands

- **Problem:** Your own command was removed if its first comment started the same way.
- **Cause:** Only the start of the comment was compared.
- **Fix:** The whole line has to match.
- **Test:** `test-install-script.sh`, “someone else's command with an old name is kept”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-049: A half-written login profile block was never repaired

- **Problem:** New apps didn’t get the cursor, and installing again didn’t help.
- **Cause:** The start marker was enough to count as installed.
- **Fix:** A block that was cut short is written again.
- **Test:** `test-install-script.sh`, “a half-written profile block is repaired”
- **Found by:** Review 1
- **Status:** Fixed

## Installing cursors

Code: `bin/cursor-style-install`

### BUG-050: A broken cursor could replace a working theme

- **Problem:** Your cursors were replaced by a file with nothing in it.
- **Cause:** Only the first four bytes were checked.
- **Fix:** The whole cursor is read before it counts as usable.
- **Test:** `test-install-failures.sh`, “$kind: the working theme is kept”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-051: A cursor with an impossible click point was accepted

- **Problem:** The theme installed but could not be loaded.
- **Cause:** The click point wasn’t checked against the picture.
- **Fix:** It has to be inside the picture.
- **Test:** `test-install-failures.sh`, “$kind: the working theme is kept”
- **Found by:** Review 3
- **Status:** Fixed

### BUG-052: A badly named cursor could empty a theme

- **Problem:** The theme was replaced by an empty folder.
- **Cause:** The name was checked after the theme had been accepted.
- **Fix:** Both steps use the same check.
- **Test:** `test-install-failures.sh`, “$kind: the working theme is kept”
- **Found by:** Review 3
- **Status:** Fixed

### BUG-053: A download that was cut short counted as complete

- **Problem:** A theme was installed with some cursors missing.
- **Cause:** The missing end of the archive wasn’t noticed.
- **Fix:** The archive has to be complete.
- **Test:** `test-install-failures.sh`, “a $kind archive that is cut short is refused”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-054: A download cut inside a file header also passed

- **Problem:** The same problem, at a point the first fix missed.
- **Cause:** Python treats a damaged header as the end of the archive.
- **Fix:** A damaged header is an error.
- **Test:** `test-install-failures.sh`, “a $kind archive that is cut short is refused”
- **Found by:** Review 3
- **Status:** Fixed

### BUG-055: Two installs at once skipped the replace question

- **Problem:** The second replaced the first without asking.
- **Cause:** Both checked for the theme before either had installed it.
- **Fix:** It is checked again under the lock, and the second install stops and says why.
- **Test:** `test-install-failures.sh`, “of two installs of one theme, one stops”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-056: Installed themes could be missing from the menu

- **Problem:** If a later theme or the switch failed, the ones already installed weren’t listed.
- **Cause:** The menu was only refreshed at the end of a full success.
- **Fix:** It is refreshed whenever something was installed.
- **Test:** `test-install-failures.sh`, “themes installed before a failure reach the menu”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-057: A menu that failed to refresh was not reported

- **Problem:** The install claimed success while the menu was out of date.
- **Cause:** The result of the refresh was ignored.
- **Fix:** It is reported as an error.
- **Test:** `test-install-failures.sh`, “a menu that cannot be refreshed is reported”
- **Found by:** Review 3
- **Status:** Fixed

### BUG-058: A hidden archive header could use up the memory

- **Problem:** A small file could fill the memory before any limit applied.
- **Cause:** Only files were counted, not the archive’s own extra data.
- **Fix:** All unpacked data counts, and the program’s memory is capped.
- **Test:** `test-install-refusals.sh`, “$kind archive is refused”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-059: Skipped files got past the size limit

- **Problem:** Large entries that weren’t installed could still be unpacked without limit.
- **Cause:** Skipped entries weren’t counted.
- **Fix:** All unpacked data counts.
- **Test:** `test-install-refusals.sh`, “$kind archive is refused”
- **Found by:** Security check
- **Status:** Fixed

### BUG-060: Downloads with the same name could not be told apart

- **Problem:** The first one was always used.
- **Cause:** The choice was matched by file name.
- **Fix:** Repeated names are numbered.
- **Test:** `test-install-store.sh`, “downloads with the same name can be told apart”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-061: A strange store listing caused a crash

- **Problem:** You saw a Python error instead of a message.
- **Cause:** Unexpected fields and broken links weren’t handled.
- **Fix:** They are skipped or explained.
- **Test:** `test-install-store.sh`, “a broken listing is explained: $field”
- **Found by:** Review 2
- **Status:** Fixed

### BUG-062: Unusual digits in a store listing also caused a crash

- **Problem:** The same problem, with digits from another alphabet.
- **Cause:** Python accepts those digits where the store uses 0 to 9.
- **Fix:** Only 0 to 9 are accepted.
- **Test:** `test-install-store.sh`, “a broken listing is explained: $field”
- **Found by:** Review 3
- **Status:** Fixed

### BUG-063: The replace question named the wrong folder

- **Problem:** It named the copy in `~/.icons`, but the new one went to `~/.local/share/icons`.
- **Cause:** The question assumed both were in the same place.
- **Fix:** It names both folders.
- **Test:** `test-install-choices.sh`, “installing over a cursor kept elsewhere names both folders”
- **Found by:** Review 4
- **Status:** Fixed

## Removing cursors

Code: `bin/cursor-style-remove`

### BUG-064: Removing one theme could break another in use

- **Problem:** The cursor in use disappeared if it borrowed files from the removed theme.
- **Cause:** Only the name of the current cursor was checked.
- **Fix:** The files it can load are compared before and after. If any are gone, it switches to the default.
- **Test:** `test-remove.sh`, “removing what the current cursor links to switches to the default”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-065: The cursor in use could be deleted without a switch

- **Problem:** The saved cursor pointed to a missing theme.
- **Cause:** Failing to read the current cursor was treated as “not in use”.
- **Fix:** Removal stops if the current cursor can’t be read.
- **Test:** `test-remove.sh`, “not knowing the current cursor stops the removal”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-066: Removing could undo a cursor you had just picked

- **Problem:** A newly installed cursor was switched back to the default.
- **Cause:** The current cursor was read before waiting for the lock.
- **Fix:** It is read while holding the lock.
- **Test:** `test-remove.sh`, “a cursor picked while waiting is kept”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-067: A pick during the menu refresh was overridden

- **Problem:** Your latest choice was replaced.
- **Cause:** The cursor was applied again after the refresh, using old information.
- **Fix:** All switching happens before the lock is released.
- **Test:** `test-remove.sh`, “a cursor picked during the menu refresh is kept”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-068: A failed deletion hid the theme and left files behind

- **Problem:** The theme was gone from the menu but still on disk.
- **Cause:** Problems with file permissions only showed up after it had been moved.
- **Fix:** Permissions are sorted out first, and leftovers in both icon folders are cleared by the next switch.
- **Test:** `test-remove.sh`, “work left in the older icons folder is removed”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-069: With copies in two folders, one could vanish silently

- **Problem:** One copy was deleted, but the message said nothing was.
- **Cause:** Each folder was finished before the next one was tried.
- **Fix:** Both are moved first. If one fails, the other is put back.
- **Test:** `test-remove.sh`, “a failure in one folder puts the other back”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-070: A link with the same name was left behind

- **Problem:** A broken link stayed in `~/.icons`.
- **Cause:** The theme it pointed to was deleted first, so the link was skipped.
- **Fix:** The list is made before anything is removed.
- **Test:** `test-remove.sh`, “a link with the same name is removed too”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-071: A failed menu refresh said the cursor was not removed

- **Problem:** The notification was wrong and named the wrong folder.
- **Cause:** All errors shared one title.
- **Fix:** It says the cursor was removed, names the right folder and mentions the menu.
- **Test:** `test-remove.sh`, “the notification still says it was removed”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-072: Two removals of one cursor both claimed success

- **Problem:** The second one named no folder.
- **Cause:** The list of cursors was read before waiting for the lock.
- **Fix:** It is read while holding the lock, and the second says the cursor isn’t there.
- **Test:** `test-remove.sh`, “of two removals of one cursor, one reports it is gone”
- **Found by:** Review 4
- **Status:** Fixed

### BUG-073: A theme’s Hyprcursor version is removed too

- **Problem:** The review expected the `hyprcursors` folder to be kept.
- **Cause:** It was counted as part of the cursor, not as other icons.
- **Fix:** Not changed. It is the same cursor in another format. See [the decision](design-decisions.md#remove-the-hyprcursor-version-too).
- **Test:** `test-remove.sh`, “a cursor's Hyprland version is removed with it”
- **Found by:** Review 4
- **Status:** Left on purpose

## Grouping and typed sizes

Code: `bin/cursor-style-menu`, `bin/cursor-style-set`

### BUG-074: Digits from another alphabet got past the size limit

- **Problem:** A size such as `٢٠٠` was saved, which Hyprland can’t read.
- **Cause:** In some languages, Bash counts those digits as 0 to 9.
- **Fix:** Sizes are checked by the same rule in every language, in the menu and in a terminal.
- **Test:** `test-switching.sh`, “digits from another alphabet are refused in a terminal”
- **Found by:** Review 5
- **Status:** Fixed

### BUG-075: Pasting several lines used only the first

- **Problem:** Pasting 36 and 999 on two lines set the size to 36.
- **Cause:** Only the first line of the answer was read.
- **Fix:** The whole answer has to be one number.
- **Test:** `test-switching.sh`, “a typed size of '$name' changes nothing”
- **Found by:** Review 5
- **Status:** Fixed

### BUG-076: Two spellings of a letter split a pack

- **Problem:** “Straße” and “STRASSE” themes weren’t grouped.
- **Cause:** Turning a name into lower case doesn’t cover every letter.
- **Fix:** Names are compared with a rule made for this.
- **Test:** `test-grouping.sh`, “letters with two spellings belong together”
- **Found by:** Review 5
- **Status:** Fixed

### BUG-077: A size box that could not open looked like a cancel

- **Problem:** Nothing happened and nothing was said.
- **Cause:** Every failure was treated as leaving the box.
- **Fix:** A notification says the menu could not be opened.
- **Test:** `test-switching.sh`, “a size box that cannot open is explained”
- **Found by:** Review 5
- **Status:** Fixed

### BUG-078: Internal row names can change

- **Problem:** When a theme is added, another theme’s name inside the menu file can change.
- **Cause:** Rows whose names look alike are numbered in order.
- **Fix:** Not changed. The whole menu is rebuilt each time, so every row still picks the right theme.
- **Test:** none
- **Found by:** Review 5
- **Status:** Left on purpose

### BUG-079: “Cursors” can still appear as a label

- **Problem:** A theme called `Cloud-cursors` shows as “Cursors” inside “Cloud”.
- **Cause:** The word is only left out when something else remains.
- **Fix:** Not changed. The other choice is two rows called “Standard”.
- **Test:** none
- **Found by:** Review 5
- **Status:** Left on purpose

### BUG-080: `tetoW` is shown as “Teto”

- **Problem:** The review expected the folder name.
- **Cause:** Its label is set by hand.
- **Fix:** Not changed. It is a nicer name, and the folder name is in the description.
- **Test:** `test-grouping.sh`, “a single theme stays on the main list”
- **Found by:** Review 5
- **Status:** Left on purpose

## Known limits

- **Force-killed work leaves files behind** until the next switch (BUG-035).
- **Links in themes you add by hand are followed**, even out of the theme's folder (BUG-036).
- **Open apps can keep the old cursor** until you restart them.
- **A theme that can't be scaled** is used at the sizes it has. Run `cursor-style-set <theme>` in a terminal to see why.
- **Two cursor pickers will clash.** If Omarchy adds its own, use one or the other.

**Not confirmed:**

- Whether dragging a file onto the install window works in every terminal. Typing or pasting the path does.
- Whether the pointer updates at once when you reinstall the cursor you are already using. Picking another cursor and then switching back loads it again.
- An early fix, commit `82161b6` ("fix cursor update fail on certain windows"), doesn't record what caused the problem, so it has no entry here.
