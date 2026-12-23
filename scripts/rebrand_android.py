#!/usr/bin/env python3
"""Apply NETBOOST's package identity, palette and original launcher mark to mqvpn."""

from __future__ import annotations

import os
import shutil
import sys
from pathlib import Path


def replace_once(path: Path, old: str, new: str) -> None:
    if not path.is_file():
        raise FileNotFoundError(f"Expected upstream file is missing: {path}")
    source = path.read_text(encoding="utf-8")
    count = source.count(old)
    if count != 1:
        raise RuntimeError(
            f"Expected exactly one match in {path} for {old!r}; found {count}. "
            "Review upstream changes before updating this rebrand script."
        )
    path.write_text(source.replace(old, new, 1), encoding="utf-8")


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: rebrand_android.py <mqvpn-checkout>", file=sys.stderr)
        return 2

    upstream = Path(sys.argv[1]).resolve()
    brand_root = Path(__file__).resolve().parent.parent / "brand"
    gradle = upstream / "android/app/build.gradle.kts"
    strings = upstream / "android/app/src/main/res/values/strings.xml"
    manifest = upstream / "android/app/src/main/AndroidManifest.xml"
    themes = upstream / "android/app/src/main/res/values/themes.xml"
    theme_kt = upstream / "android/app/src/main/kotlin/com/mqvpn/app/ui/theme/Theme.kt"

    replace_once(
        gradle,
        'applicationId = "org.mqvpn.app"',
        'applicationId = "com.netboost.mobile"',
    )
    replace_once(
        gradle,
        "versionCode = 53",
        'versionCode = System.getenv("NETBOOST_VERSION_CODE")?.toIntOrNull() ?: 1',
    )
    replace_once(
        gradle,
        'versionName = "0.25.0"',
        'versionName = System.getenv("NETBOOST_VERSION_NAME") ?: "0.1.0"',
    )
    replace_once(strings, "<string name=\"app_name\">mqvpn</string>",
                 "<string name=\"app_name\">NETBOOST</string>")
    replace_once(strings, "<string name=\"notification_channel_name\">mqvpn VPN</string>",
                 "<string name=\"notification_channel_name\">NETBOOST connection</string>")
    replace_once(manifest, '@style/Theme.Mqvpn', '@style/Theme.NetBoost')
    replace_once(themes, 'name="Theme.Mqvpn"', 'name="Theme.NetBoost"')

    palette = {
        "0xFFF5F5F7": "0xFFF3F7F8",
        "0xFF1D1D1F": "0xFF142B32",
        "0xFF86868B": "0xFF61767D",
        "0x14000000": "0x140B282D",
        "0xFF0071E3": "0xFF087E83",
        "0xFF34C759": "0xFF229D6A",
        "0xFFFF9500": "0xFFC9892F",
        "0x1A787880": "0x1A6C878A",
        "0x38787880": "0x326C878A",
        "0xFF1E1E20": "0xFF08171C",
        "0xFF2B2B2E": "0xFF11262D",
        "0xFFF5F5F7": "0xFFEAF4F3",
        "0xFF98989D": "0xFF9BB0B3",
        "0x1AFFFFFF": "0x1FFFFFFF",
        "0xFF0A84FF": "0xFF2CD2C4",
        "0xFF30D158": "0xFFB7ED78",
        "0xFFFF453A": "0xFFFF7771",
        "0xFFFF9F0A": "0xFFF1B65D",
        "0x33787880": "0x33B8D4D0",
        "0x5C787880": "0x5CB8D4D0",
    }
    theme_text = theme_kt.read_text(encoding="utf-8")
    # The original light/dark theme share one text colour, so replace the
    # light palette first and then the dark block with context-aware edits.
    light_old = """    val light = MqColors(
        win = Color(0xFFF5F5F7), card = Color(0xFFFFFFFF), text = Color(0xFF1D1D1F),
        t2 = Color(0xFF86868B), sep = Color(0x14000000), accent = Color(0xFF0071E3),
        green = Color(0xFF34C759), red = Color(0xFFFF3B30), orange = Color(0xFFFF9500),
        fill = Color(0x1A787880), fill2 = Color(0x38787880), segsh = Color(0x29000000),
    )
"""
    light_new = """    val light = MqColors(
        win = Color(0xFFF3F7F8), card = Color(0xFFFFFFFF), text = Color(0xFF142B32),
        t2 = Color(0xFF61767D), sep = Color(0x140B282D), accent = Color(0xFF087E83),
        green = Color(0xFF229D6A), red = Color(0xFFD85D5D), orange = Color(0xFFC9892F),
        fill = Color(0x1A6C878A), fill2 = Color(0x326C878A), segsh = Color(0x29000000),
    )
"""
    dark_old = """    val dark = MqColors(
        win = Color(0xFF1E1E20), card = Color(0xFF2B2B2E), text = Color(0xFFF5F5F7),
        t2 = Color(0xFF98989D), sep = Color(0x1AFFFFFF), accent = Color(0xFF0A84FF),
        green = Color(0xFF30D158), red = Color(0xFFFF453A), orange = Color(0xFFFF9F0A),
        fill = Color(0x33787880), fill2 = Color(0x5C787880), segsh = Color(0x80000000),
    )
"""
    dark_new = """    val dark = MqColors(
        win = Color(0xFF08171C), card = Color(0xFF11262D), text = Color(0xFFEAF4F3),
        t2 = Color(0xFF9BB0B3), sep = Color(0x1FFFFFFF), accent = Color(0xFF2CD2C4),
        green = Color(0xFFB7ED78), red = Color(0xFFFF7771), orange = Color(0xFFF1B65D),
        fill = Color(0x33B8D4D0), fill2 = Color(0x5CB8D4D0), segsh = Color(0x80000000),
    )
"""
    if theme_text.count(light_old) != 1 or theme_text.count(dark_old) != 1:
        raise RuntimeError("Upstream theme tokens changed; review NETBOOST palette patch.")
    theme_kt.write_text(
        theme_text.replace(light_old, light_new, 1).replace(dark_old, dark_new, 1),
        encoding="utf-8",
    )

    assets = {
        brand_root / "android/ic_launcher_foreground.xml":
            upstream / "android/app/src/main/res/drawable/ic_launcher_foreground.xml",
        brand_root / "android/ic_launcher_monochrome.xml":
            upstream / "android/app/src/main/res/drawable/ic_launcher_monochrome.xml",
        brand_root / "android/ic_launcher_background.xml":
            upstream / "android/app/src/main/res/values/ic_launcher_background.xml",
        brand_root / "netboost-mark.svg":
            upstream / "android/app/src/main/ic_launcher-source.svg",
    }
    for source, destination in assets.items():
        if not source.is_file():
            raise FileNotFoundError(f"NETBOOST brand asset missing: {source}")
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, destination)

    # Keep the external protocol scheme mqvpn:// intact: server invitation
    # links are generated by the upstream relay and are still the accepted format.
    print("NETBOOST branding applied successfully.")
    print("Android package: com.netboost.mobile")
    print("Application links: mqvpn:// (upstream relay URI)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
