#!/usr/bin/env bash
# ══════════════════════════════════════════════════════════════════════
#  PromptMusic — macOS Build Script
#  Usage:  chmod +x build.sh && ./build.sh
# ══════════════════════════════════════════════════════════════════════
set -e

PYTHON=${PYTHON:-python3}
echo "Using Python: $($PYTHON --version)"

# ── 1. Create a virtual environment ───────────────────────────────────
if [ ! -d ".venv" ]; then
    echo "Creating virtual environment…"
    $PYTHON -m venv .venv
fi
source .venv/bin/activate

# ── 2. Upgrade pip and install deps ───────────────────────────────────
echo "Installing dependencies…"
pip install --upgrade pip --quiet
pip install -r requirements.txt --quiet

# ── 3. Install PyInstaller ────────────────────────────────────────────
echo "Installing PyInstaller…"
pip install "pyinstaller>=6.0" --quiet

# ── 4. Generate icon assets ───────────────────────────────────────────
echo "Generating app icon…"
pip install Pillow --quiet

# Create the PNG iconset
python assets/create_icon.py

# Convert iconset → .icns (requires macOS iconutil)
if command -v iconutil &>/dev/null; then
    bash assets/make_icns.sh
    echo "    icon.icns created ✅"
else
    echo "    ⚠️  iconutil not found — skipping .icns (PNG will be used instead)"
    # Patch spec to fall back to PNG
    sed -i '' "s|icon='assets/icon.icns'|icon=None|g" PromptMusic.spec 2>/dev/null || true
fi

# ── 5. Clean previous build ───────────────────────────────────────────
rm -rf dist/ build/ __pycache__
find . -name "*.pyc" -delete

# ── 6. Run PyInstaller ────────────────────────────────────────────────
echo "Building PromptMusic.app…"
pyinstaller PromptMusic.spec \
    --noconfirm \
    --log-level WARN

# ── 7. Report result ──────────────────────────────────────────────────
if [ -d "dist/PromptMusic.app" ]; then
    echo ""
    echo "✅  Build successful!"
    echo "    App location: $(pwd)/dist/PromptMusic.app"
    echo ""
    echo "To open:   open dist/PromptMusic.app"
    echo "To move:   mv dist/PromptMusic.app /Applications/"
    echo ""
else
    echo "❌  Build failed.  Check output above for errors."
    exit 1
fi
