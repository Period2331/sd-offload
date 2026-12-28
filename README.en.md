# SDOffload

[繁體中文](README.md) | **English**

Automatically detects inserted SD cards, opens a confirmation dialog before copying, creates flat `YYYY-MM-DD` folders based on photo/video **shooting dates**, and lets you choose where to store them.

- **No extra dependencies**: Built purely with the Python standard library and packaged as standalone executables.
- **Safe copy-only workflow**: Never deletes or modifies SD card originals; writes through atomic `.sd-offload_tmp` temp files and renames upon completion to prevent corrupted files if interrupted.
- **Accurate shooting-date detection**: Reads EXIF, RAW, and embedded video metadata without UTC timezone date shifts.

## Download

- **Windows**: [SDOffload-v1.5.3-windows-x64.exe](https://github.com/Period2331/sd-offload/releases/download/v1.5.3/SDOffload-v1.5.3-windows-x64.exe)
- **macOS**: [SDOffload-v1.5.3-macos.zip](https://github.com/Period2331/sd-offload/releases/download/v1.5.3/SDOffload-v1.5.3-macos.zip)

> **macOS first-launch guide** (unsigned app; newer macOS versions removed right-click **Open**):
> 1. **System Settings (no Terminal required)**: Unzip and drag `SDOffload.app` into **Applications**, double-click it once (click **Done** on the warning dialog, do not move to Trash), then open **System Settings → Privacy & Security**, scroll down, click **Open Anyway**, and enter your password.
> 2. **One-line Terminal command** (if macOS reports the app is damaged or no button appears): After moving `SDOffload.app` into **Applications**, run:
>    `xattr -cr /Applications/SDOffload.app && open /Applications/SDOffload.app`
>    (If still in **Downloads**, replace the path with `~/Downloads/SDOffload.app`; or type `xattr -cr ` with a trailing space, drag `SDOffload.app` into Terminal, press Enter, and double-click the app.)
> 3. **Apple Silicon (M1–M4)**: If prompted to install Rosetta 2 on first launch, click **Install** to run the app.

## Features

1. **Background SD card detection**: Triggers only for removable drives containing a `DCIM` folder by default to avoid false positives from regular USB flash drives (configurable in Settings).
2. **Confirmation & destination picker**: Scans and previews file counts and sizes per `YYYY-MM-DD` folder before copying. Choose any destination directory (including paths pasted with outer quotes from Windows 11 **Copy as path**) and optionally remember it as the default.
3. **Custom folder naming & default date formats**: Supports 7 date formats (`YYYY-MM-DD`, `YYYY.MM.DD`, `YYYY.M.D` e.g. `2026.1.3`, `YYYY-M-D`, `YYYYMMDD`, `YYYY_MM_DD`, `YYYY_M_D`), auto-detects formats while typing, and can save your preferred format as the default. Also supports renaming, appending event notes (e.g., `2026.1.3(Event)`, `2026-12-26_Tokyo`), appending a suffix across multiple dates, merging into a single folder, or double-clicking preview rows to rename individually.
4. **Automatic `RAW` / `JPG` routing** (videos, PNG, HEIC, and other formats go directly inside the date/custom folder):
   - If top-level `RAW` / `JPG` subfolders **already exist** (case-insensitive), date folders are placed inside them:
     - `D:\Photos\JPG\2026-12-22\IMG_0001.JPG`
     - `D:\Photos\RAW\2026-12-22\IMG_0001.CR2`
   - If top-level `RAW` / `JPG` subfolders **do not exist**, `jpg` / `raw` subfolders are created under each date folder:
     - `D:\Photos\2026-12-22\jpg\IMG_0001.JPG`
     - `D:\Photos\2026-12-22\raw\IMG_0001.CR2`
5. **Real-time transfer progress & speed**: Smooth byte-level progress bar (updates mid-file for large videos), percentage, copied/total bytes, live speed (MB/s), and ETA. Shows a summary of total bytes, elapsed time, and average speed when complete.
6. **Duplicate protection**: Skips files with matching name and size by default; can be switched to **always auto-rename** or **overwrite existing files** (handles read-only destination files automatically).
7. **System Light / Dark mode**: Automatically follows Windows and macOS appearance settings (including Windows dark title bars) and updates live when the OS theme changes.
8. **Scrollable layouts & high-DPI support**: Dialogs scroll smoothly on smaller screens and wrap long text cleanly without clipping.
9. **Built-in update checker & silent one-click updater**: Checks GitHub Releases automatically on launch (or manually via the menu). Windows installs/relocates to `%LOCALAPPDATA%\SDOffload\SDOffload.exe`, registers a Start Menu shortcut (with optional Desktop shortcut), refreshes Explorer icon caches, removes old binaries, and updates silently using a hidden PowerShell updater while preserving your settings. Blocks updates while an import is actively copying files.
10. **System tray menu / macOS control panel**:
   - Manual scan folder / drive...
   - Open last destination folder
   - Pause / resume auto-detection
   - Settings... (also opened by double-clicking the Windows tray icon)
   - Check for updates...
   - Open log file
   - Quit

## Usage

1. Download and launch the app (run `SDOffload.exe` on Windows; unzip and open `SDOffload.app` on macOS).
2. On first launch, the **Settings** window opens automatically so you can:
   - Choose your default destination folder
   - Enable **Launch on startup**
   - Toggle the `DCIM`-only removable drive filter
   - Configure duplicate handling and supported file extensions
3. Once running, inserting an SD card automatically opens the confirmation dialog. On Windows, right-click the system tray icon to access the menu.

## Supported Formats

- **Photos**: `.jpg`, `.jpeg`, `.png`, `.heic`, `.heif`, `.tif`, `.tiff`, `.webp`
- **RAW**: `.cr2`, `.cr3`, `.nef`, `.arw`, `.dng`, `.raf`, `.orf`, `.rw2`, `.pef`, `.srw`, `.3fr`
- **Videos**: `.mp4`, `.mov`, `.m4v`, `.avi`, `.mts`, `.m2ts`, `.mkv`, `.3gp`, `.insv`

## Shooting Date Detection Order

1. **JPEG / RAW (`CR2`, `NEF`, `ARW`, `DNG`, `ORF`, `PEF`, `SRW`, `RW2`, `TIFF`, `3FR`, `RAF`)**: Reads EXIF `DateTimeOriginal`, then `DateTimeDigitized`, then IFD0 `DateTime`.
2. **Canon `CR3` / `HEIC` / `HEIF` / `MP4` / `MOV` / `M4V` / `3GP` / `INSV`**:
   - First checks embedded CR3 EXIF (`CMT2` / `CMT1`)
   - Next reads QuickTime `©day` / ISO 8601 local timestamp strings (preserves local shooting date)
   - Then reads `mvhd` creation time converted to the local timezone
3. **Fallback**: If metadata is missing or invalid (e.g., `0000:00:00 00:00:00`), falls back to the file modification time (`mtime`).

## FAQ

- **Nothing happens when inserting an SD card?**
  - Verify auto-detection is not paused in the tray menu or macOS control panel.
  - If the card does not have a `DCIM` folder, uncheck the `DCIM`-only filter in Settings or use **Manual scan folder / drive...**.
  - Check `sd-offload.log` via **Open log file** in the menu for detection logs.
- **Where are login startup entries stored?**
  - Windows: `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` under `SDOffload` (removed automatically when disabled and saved).
  - macOS: `~/Library/LaunchAgents/com.sd-offload.app.plist` (removed automatically when disabled and saved).
- **Startup stopped working after moving the executable or project folder?**
  - Relaunch the app, open Settings, and click **Save** once to refresh the startup path.

## Changelog

- [Full Changelog (CHANGELOG.md)](CHANGELOG.md)
- [All Releases (GitHub Releases)](https://github.com/Period2331/sd-offload/releases)

## Development & Building

### Run from source (Python 3.12+)
- Windows: double-click [start.bat](start.bat) (or run `start.bat --settings` to open Settings directly)
- macOS / Linux: `python3 main.py`

### Build Windows standalone `.exe`
Run [build_win.bat](build_win.bat). It generates the icon, checks PyInstaller, and outputs `dist/SDOffload.exe`.

### Build macOS `.app`
PyInstaller must run on the target OS. Use either method:
1. **Build locally on macOS**: run [build_mac.sh](build_mac.sh):
   ```bash
   chmod +x build_mac.sh
   ./build_mac.sh
   ```
   Outputs `dist/SDOffload-macOS.zip` (containing `SDOffload.app`).
2. **Build via GitHub Actions**: Go to **Actions → Build Executables → Run workflow** (or push a `v*` tag) to build both Windows and macOS artifacts automatically (workflow: [.github/workflows/build.yml](.github/workflows/build.yml)).
