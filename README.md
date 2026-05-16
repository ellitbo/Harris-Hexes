# Simplified Hexes

A small Godot 4.4 game prototype.

## Play From GitHub

For a public release, upload the files from `release/` to a GitHub Release:

- `SimplifiedHexes-macOS.zip`
- `SimplifiedHexes-windows.zip`
- `SimplifiedHexes-linux.zip`

Players can download the archive for their system, unzip it, and run the game.

macOS users may need to right-click the app and choose **Open** the first time because the build is unsigned.

Linux users may need to mark the executable as runnable:

```sh
chmod +x SimplifiedHexes-linux.x86_64
```

## Build Release Files

Install Godot 4.4.1 with export templates, then run:

```sh
scripts/export_release.sh
```

The script exports macOS, Windows, and Linux builds into `builds/`, then creates upload-ready archives in `release/`.
