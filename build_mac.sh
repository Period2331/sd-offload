#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "[1/4] Ensuring PyInstaller is installed..."
if ! python3 -m PyInstaller --version >/dev/null 2>&1; then
    python3 -m pip install pyinstaller
fi

echo "[2/4] Building dist/SDOffload.app ..."
python3 -m PyInstaller --noconfirm --clean --onedir --windowed --name SDOffload main.py

echo "[3/4] Applying ad-hoc code signature..."
codesign --force --deep --sign - dist/SDOffload.app
codesign --verify --deep --verbose=2 dist/SDOffload.app

echo "[4/4] Archiving dist/SDOffload-macOS.zip ..."
cd dist
rm -f SDOffload-macOS.zip
ditto -c -k --sequesterRsrc --keepParent SDOffload.app SDOffload-macOS.zip

echo "Build complete: $(pwd)/SDOffload-macOS.zip"
