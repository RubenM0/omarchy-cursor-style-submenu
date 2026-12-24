# omarchy-cursor-style-submenu

A personal problem with Omarchy's customisation is the lack of cursor customisation. This adds a Cursor Style row under Appearance in the Omarchy menu. Picking a cursor theme switches the cursor (who would've guessed). Omarchy default restores the default Adwaita and the 24 size. Size lets you change the cursor size. Speed changes pointer sensitivity from -1 to 1. 0 is Omarchy's default and does not change mouse acceleration.

## Install

```bash
git clone https://github.com/RubenM0/omarchy-cursor-style-submenu.git
cd omarchy-cursor-style-submenu
./install.sh
```

## Themes

Pick **Install…** in Appearance → Cursor Style, or **Cursor Style** in Install → Style. Then give it one of these:

- a page from [GNOME-Look](https://www.gnome-look.org/browse?cat=107), Pling or OpenDesktop
- a direct `https` link to an archive
- the path of an archive you already have

It works with tar and zip archives. Only the cursor files are copied, nothing in the archive is run, and it asks before replacing a theme you already have. Downloads can be up to 100 MB. It needs `curl` and `gum`, which come with Omarchy.

It tells you which folder each theme was installed in, so you can look at the files or change them yourself.

To remove one, pick **Remove…** in Appearance → Cursor Style, or **Cursor Style** in the Remove menu. There is no undo, so you would have to install it again. Removing the cursor you are using switches to Omarchy's default first. Only cursors in your own folders are offered. Its Hyprland version goes with it. If a theme also has other icons, only its cursors are removed, and if it is a link, only the link is. The message says which folder was removed.

You can also do it by hand. Put each theme in `~/.local/share/icons/` (or `~/.icons/`). Themes already in `/usr/share/icons/` are included too. The folder name is the theme name. A theme is a folder that contains `cursors/`.

After adding or removing a theme by hand, reload the menu:

```bash
cursor-menu reload
```

That rescans those folders and reloads Appearance → Cursor Style, the same way `hyprctl reload` reloads Hyprland. Three or more themes that start with the same word share a submenu, so a pack such as Bibata takes up one row. Large packs are split further. Everything else is listed on the Cursor Style menu.

## A personal favourite cursor to get started

- [Korkhon 2.0](https://www.gnome-look.org/p/2374211)

## Sizes

Pick a size from the list, or **Custom…** to type any size from 8 to 128.

Cursor themes contain pictures at fixed sizes, and Hyprland shows the nearest one. When a theme does not ship the size you pick, a scaled copy is made next to your themes as `cursor-style-scaled-<theme>-<size>`. The original theme is not changed, and only the copy in use is kept. Whole multiples stay crisp and other sizes are smoothed.

## Apps

`install.sh` adds a marked block to your login profile (`~/.bash_profile`, or `~/.bash_login` or `~/.profile` if that is what you use) and saves a backup next to it. Omarchy launches apps through a login shell, so the block gives them the current cursor without restarting the shell.

Switching also writes the GTK cursor settings and `~/.icons/default`, so XWayland and GTK apps follow the same theme and size. An app that is already open may keep the old cursor until it is restarted.

## Switch from a terminal

```bash
cursor-menu reload
cursor-style-install https://www.gnome-look.org/p/2374211
cursor-style-remove "Korkhon 2.0"
cursor-style-set tetoW
cursor-style-set --default
cursor-style-set --size 32
cursor-style-set --size custom
cursor-style-set --speed 0.25
cursor-style-set --speed 0
cursor-style-current
cursor-style-size
cursor-style-speed
```

## Upgrading

Older versions installed commands named `omarchy-cursor-*`. Running `./install.sh` replaces them with `cursor-style-*` and moves the menu from Style to Appearance, where Omarchy 4.6 expects it.

Newer Omarchy versions have their own **Cursors** menu in Appearance, which is why this one is called **Cursor Style**. Use one or the other. Both set the cursor at login, and this one loads later, so its cursor and size win.

## Tests

```bash
tests/run.sh
```

The tests use a temporary home folder and stand-ins for the desktop commands, so they do not change your cursor.

## Documentation

If something goes wrong, or you want to change the plugin, start with [docs/README.md](docs/README.md). It has a troubleshooting table that people and coding agents can follow, and links to:

- [How it works](docs/how-it-works.md): each feature and the files behind it
- [Design decisions](docs/design-decisions.md): why it is built this way
- [Bug log](docs/bug-log.md): earlier bugs, their fixes and the known limits

## Licence

[MIT](LICENSE)
