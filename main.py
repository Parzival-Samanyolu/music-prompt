#!/usr/bin/env python3
"""
main.py — PromptMusic entry point
"""

import sys
import os

# Ensure the project root is on sys.path when running from source
_HERE = os.path.dirname(os.path.abspath(__file__))
if _HERE not in sys.path:
    sys.path.insert(0, _HERE)

# Silence unnecessary warnings from numpy / scipy on macOS
os.environ.setdefault('PYTHONWARNINGS', 'ignore')

from PyQt6.QtWidgets import QApplication
from PyQt6.QtCore    import Qt
from PyQt6.QtGui     import QIcon

from src.ui.main_window import MainWindow


def _find_icon() -> str | None:
    """Return the path to the app icon PNG, or None if not found."""
    candidates = [
        os.path.join(_HERE, "assets", "icon.png"),
        os.path.join(_HERE, "assets", "icon.icns"),
    ]
    for p in candidates:
        if os.path.exists(p):
            return p
    return None


def main() -> None:
    # Enable high-DPI support
    QApplication.setHighDpiScaleFactorRoundingPolicy(
        Qt.HighDpiScaleFactorRoundingPolicy.PassThrough
    )

    app = QApplication(sys.argv)
    app.setApplicationName("PromptMusic")
    app.setOrganizationName("PromptMusic")
    app.setApplicationVersion("1.0.0")

    # Set app icon (dock + taskbar)
    icon_path = _find_icon()
    if icon_path:
        app.setWindowIcon(QIcon(icon_path))

    window = MainWindow()
    window.show()

    sys.exit(app.exec())


if __name__ == "__main__":
    main()
