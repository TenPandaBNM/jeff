#!/usr/bin/env python3
"""Inject Tauri v2 release signing into src-tauri/gen/android/app/build.gradle.kts."""

import sys
from pathlib import Path

GRADLE_PATH = Path("src-tauri/gen/android/app/build.gradle.kts")

SIGNING_BLOCK = """    signingConfigs {
        create("release") {
            val keystorePropertiesFile = rootProject.file("keystore.properties")
            if (keystorePropertiesFile.exists()) {
                val keystoreProperties = Properties()
                keystoreProperties.load(FileInputStream(keystorePropertiesFile))
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }
"""


def main() -> int:
    if not GRADLE_PATH.exists():
        print(
            f"ERROR: {GRADLE_PATH} not found. Run `cargo tauri android init` first.",
            file=sys.stderr,
        )
        return 1

    text = GRADLE_PATH.read_text(encoding="utf-8")

    for import_line in (
        "import java.util.Properties",
        "import java.io.FileInputStream",
    ):
        if import_line not in text:
            text = import_line + "\n" + text

    if "signingConfigs {" not in text:
        anchor = "    buildTypes {"
        if anchor not in text:
            print(
                "ERROR: Could not find `buildTypes {` in build.gradle.kts",
                file=sys.stderr,
            )
            return 1
        text = text.replace(anchor, SIGNING_BLOCK + anchor, 1)

    if 'signingConfig = signingConfigs.getByName("release")' not in text:
        release_anchor = 'getByName("release") {'
        if release_anchor not in text:
            print(
                'ERROR: Could not find `getByName("release") {` in build.gradle.kts',
                file=sys.stderr,
            )
            return 1
        text = text.replace(
            release_anchor,
            release_anchor + '\n            signingConfig = signingConfigs.getByName("release")',
            1,
        )

    GRADLE_PATH.write_text(text, encoding="utf-8")
    print(f"Configured release signing in {GRADLE_PATH}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
