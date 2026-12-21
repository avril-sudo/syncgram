"""Applies the Syncgram rebrand to the Nicegram-iOS checkout.

Runs against C:\\Users\\Professional\\Desktop\\123\\Nicegram-iOS-master.
Every touched file is backed up under syncgram/backup/<timestamp>/.
Internal module names stay `Nicegram`; only user-visible branding, the bundle id
and the app display name become Syncgram.

Usage:
    python tools/rebrand.py --dry-run
    python tools/rebrand.py
"""

import argparse
import os
import re
import shutil
import sys
import time
import io

sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

ROOT = r"C:\Users\Professional\Desktop\123"
NG = os.path.join(ROOT, "Nicegram-iOS-master")
BACKUP_ROOT = os.path.join(ROOT, "syncgram", "backup")

BRAND_OLD = "Nicegram"
BRAND_NEW = "Syncgram"

changes = []
dry_run = False


def rel(path):
    return os.path.relpath(path, NG)


def backup(path):
    if dry_run:
        return
    dst = os.path.join(BACKUP_ROOT, time.strftime("%Y%m%d-%H%M%S"), rel(path))
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    if not os.path.exists(dst):
        shutil.copy2(path, dst)


def write_text(path, text):
    if dry_run:
        return
    backup(path)
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(text)


def read_text(path):
    with open(path, encoding="utf-8", newline="") as f:
        return f.read()


def replace_exact(path, old, new, expect=1, label=""):
    p = os.path.join(NG, path)
    text = read_text(p)
    count = text.count(old)
    if count == 0 and text.count(new) == expect:
        changes.append(f"{path}: already {new!r} (x{expect})")
        return
    if count != expect:
        raise SystemExit(
            f"[FAIL] {path}: expected {expect} occurrence(s) of {old!r}, found {count}"
        )
    text = text.replace(old, new)
    write_text(p, text)
    changes.append(f"{path}: {label or old!r} -> {new!r} (x{count})")


def replace_regex(path, pattern, repl, expect=None, label=""):
    p = os.path.join(NG, path)
    text = read_text(p)
    new_text, n = re.subn(pattern, repl, text)
    if n == 0:
        if expect:
            raise SystemExit(f"[FAIL] {path}: regex {pattern!r} matched 0 (expected {expect})")
        return
    if expect is not None and n != expect:
        raise SystemExit(f"[FAIL] {path}: regex {pattern!r} matched {n} (expected {expect})")
    write_text(p, new_text)
    changes.append(f"{path}: {label or pattern} (x{n})")


def rewrite_strings_file(path):
    """Replace the brand inside values only, never inside localization keys."""
    p = os.path.join(NG, path)
    text = read_text(p)
    out = []
    replaced = 0
    for line in text.splitlines(keepends=True):
        in_quote = False
        eq = -1
        for i, ch in enumerate(line):
            if ch == '"' and (i == 0 or line[i - 1] != "\\"):
                in_quote = not in_quote
            elif ch == "=" and not in_quote:
                eq = i
                break
        if eq < 0:
            out.append(line)
            continue
        head, tail = line[: eq + 1], line[eq + 1 :]
        n = tail.count(BRAND_OLD)
        replaced += n
        out.append(head + tail.replace(BRAND_OLD, BRAND_NEW))
    if replaced:
        write_text(p, "".join(out))
        changes.append(f"{path}: {replaced} localized value(s) -> {BRAND_NEW}")


def main():
    global dry_run
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    dry_run = args.dry_run

    if not os.path.isdir(NG):
        raise SystemExit(f"missing checkout: {NG}")

    # 1. Localized values across every language (keys keep their Nicegram prefix).
    lproj_dir = os.path.join(NG, "Telegram", "Telegram-iOS")
    strings_files = []
    for name in sorted(os.listdir(lproj_dir)):
        if not name.endswith(".lproj"):
            continue
        for f in sorted(os.listdir(os.path.join(lproj_dir, name))):
            if f.endswith(".strings"):
                strings_files.append(os.path.join("Telegram", "Telegram-iOS", name, f))
    for f in strings_files:
        rewrite_strings_file(f)

    # 2. Non-localized user-visible Swift literals.
    replace_exact(
        r"submodules\TelegramPresentationData\Sources\PresentationData.swift",
        'name = "Nicegram"',
        'name = "Syncgram"',
        label="theme display name",
    )
    replace_exact(
        r"submodules\TelegramPresentationData\Sources\PresentationTheme.swift",
        '.custom("Nicegram")',
        '.custom("Syncgram")',
        label="theme reference name",
    )
    replace_exact(
        r"submodules\TelegramUI\Sources\TelegramRootController.swift",
        'title: "Nicegram"',
        'title: "Syncgram"',
        label="assistant tab title",
    )
    replace_exact(
        r"Nicegram\NGUtils\Sources\StringUtils.swift",
        'with: "Nicegram"',
        'with: "Syncgram"',
        label="Telegram->Syncgram helper",
    )
    replace_exact(
        r"submodules\SettingsUI\Sources\Themes\ThemeSettingsAppIconItem.swift",
        'name = "Nicegram"',
        'name = "Syncgram"',
        label="icon name 1",
    )
    replace_exact(
        r"submodules\SettingsUI\Sources\Themes\ThemeSettingsAppIconItem.swift",
        'name = "Nicegram Light"',
        'name = "Syncgram Light"',
        label="icon name 2",
    )
    replace_exact(
        r"submodules\SettingsUI\Sources\Themes\ThemeSettingsAppIconItem.swift",
        'name = "NG 2023"',
        'name = "Syncgram Night"',
        label="icon name 3",
    )
    for old, new in [
        ('name = "NGC Classic"', 'name = "Sync Classic"'),
        ('name = "NGC Onyx"', 'name = "Sync Onyx"'),
        ('name = "NGC Ruby"', 'name = "Sync Ruby"'),
        ('name = "NGC Watercolor"', 'name = "Sync Watercolor"'),
    ]:
        replace_exact(
            r"submodules\SettingsUI\Sources\Themes\ThemeSettingsAppIconItem.swift",
            old,
            new,
            label="community icon name",
        )
    replace_exact(
        r"submodules\DebugSettingsUI\Sources\DebugController.swift",
        'title: "Send Nicegram Logs"',
        'title: "Send Syncgram Logs"',
        label="debug logs",
    )
    replace_exact(
        r"submodules\DebugSettingsUI\Sources\DebugController.swift",
        'title: "Send Nicegram Call Recorder Logs"',
        'title: "Send Syncgram Call Recorder Logs"',
        label="debug call logs",
    )
    replace_exact(
        r"submodules\DebugSettingsUI\Sources\DebugController.swift",
        'text: .plain("Nicegram for iOS ',
        'text: .plain("Syncgram for iOS ',
        label="debug about",
    )
    replace_exact(
        r"Telegram\WatchApp\tgwatch Watch App\Auth\QrLoginView.swift",
        'Log in to Nicegram by QR Code',
        'Log in to Syncgram by QR Code',
        label="watch QR login",
    )

    # 3. App identity in the Bazel build.
    replace_exact(
        r"Telegram\BUILD",
        """    <key>CFBundleDisplayName</key>
    <!-- Nicegram Rebrand: 'Telegram' changed to 'Nicegram' -->
    <string>Nicegram</string>""",
        """    <key>CFBundleDisplayName</key>
    <!-- Syncgram Rebrand: 'Telegram' changed to 'Syncgram' -->
    <string>Syncgram</string>""",
        expect=2,
        label="CFBundleDisplayName",
    )
    replace_exact(
        r"Telegram\BUILD",
        """        <key>NSUbiquitousContainerName</key>
            <string>Nicegram</string>""",
        """        <key>NSUbiquitousContainerName</key>
            <string>Syncgram</string>""",
        label="iCloud container name",
    )
    replace_exact(
        r"Telegram\BUILD",
        """                <string>telegram</string>
                <!-- Nicegram URL schemes -->
                <string>nicegram</string>""",
        """                <string>telegram</string>
                <!-- Nicegram URL schemes -->
                <string>nicegram</string>
                <!-- Syncgram URL scheme -->
                <string>syncgram</string>""",
        label="URL scheme",
    )
    replace_exact(
        r"Telegram\BUILD",
        """nicegram_bundle_ids = [
    "ph.telegra.Telegraph",
    "org.telegram.Telegram-iOS",
    "app.nicegram",
]""",
        """nicegram_bundle_ids = [
    "ph.telegra.Telegraph",
    "org.telegram.Telegram-iOS",
    "app.nicegram",
    "app.syncgram",
]""",
        label="entitlement bundle id",
    )
    replace_exact(
        r"Telegram\BUILD",
        """store_bundle_ids = [
    # Nicegram BundleIds, 'app.nicegram' added
    "app.nicegram",
    "ph.telegra.Telegraph",
]""",
        """store_bundle_ids = [
    # Nicegram BundleIds, 'app.nicegram' added
    "app.nicegram",
    # Syncgram
    "app.syncgram",
    "ph.telegra.Telegraph",
]""",
        label="store bundle id",
    )

    # 4. Watch app companion id.
    replace_exact(
        r"Telegram\prebuilt_watchos.bzl",
        'attr.string(default = "app.nicegram.watchkitapp")',
        'attr.string(default = "app.syncgram.watchkitapp")',
        label="watch bundle default",
    )
    replace_exact(
        r"Telegram\prebuilt_watchos_patch.sh",
        "The bundle 'app.nicegram'",
        "The bundle 'app.syncgram'",
        label="watch signing note",
    )
    replace_exact(
        r"Telegram\WatchApp\project.yml",
        "bundle id app.nicegram.watchkitapp, a companion of app.nicegram",
        "bundle id app.syncgram.watchkitapp, a companion of app.syncgram",
        label="watch comment",
    )
    replace_exact(
        r"Telegram\WatchApp\project.yml",
        "bundleIdPrefix: app.nicegram   # app.nicegram.watchkitapp, child of the main Nicegram app id",
        "bundleIdPrefix: app.syncgram   # app.syncgram.watchkitapp, child of the main Syncgram app id",
        label="watch prefix",
    )
    replace_exact(
        r"Telegram\WatchApp\project.yml",
        "CFBundleDisplayName: Nicegram",
        "CFBundleDisplayName: Syncgram",
        label="watch display name",
    )
    replace_exact(
        r"Telegram\WatchApp\project.yml",
        "WKCompanionAppBundleIdentifier: app.nicegram",
        "WKCompanionAppBundleIdentifier: app.syncgram",
        label="watch companion id",
    )
    replace_exact(
        r"Telegram\WatchApp\project.yml",
        "PRODUCT_BUNDLE_IDENTIFIER: app.nicegram.watchkitapp",
        "PRODUCT_BUNDLE_IDENTIFIER: app.syncgram.watchkitapp",
        label="watch bundle id",
    )
    replace_exact(
        r"Telegram\WatchApp\tgwatch.xcodeproj\project.pbxproj",
        "PRODUCT_BUNDLE_IDENTIFIER = app.nicegram.watchkitapp;",
        "PRODUCT_BUNDLE_IDENTIFIER = app.syncgram.watchkitapp;",
        expect=2,
        label="watch pbxproj id",
    )
    replace_exact(
        r"Telegram\WatchApp\tgwatch Watch App\Info.plist",
        "<string>Nicegram</string>",
        "<string>Syncgram</string>",
        label="watch Info.plist name",
    )

    # 5. App bundle id in runtime configs and CI.
    replace_exact(
        r"Telegram\Telegram-iOS\GoogleService-Info.plist",
        "<string>app.nicegram</string>",
        "<string>app.syncgram</string>",
        label="Firebase bundle id",
    )
    replace_exact(
        r"Telegram\Telegram-iOS\Config-Fork.xcconfig",
        "APP_NAME=Telegram Fork",
        "APP_NAME=Syncgram",
        label="fork APP_NAME",
    )
    replace_exact(
        r"Telegram\Telegram-iOS\Config-Fork.xcconfig",
        "APP_BUNDLE_ID=fork.telegram.Fork",
        "APP_BUNDLE_ID=app.syncgram",
        label="fork bundle id",
    )
    replace_exact(
        r"Telegram\Telegram-iOS\Config-Fork.xcconfig",
        "APP_SPECIFIC_URL_SCHEME=tgfork",
        "APP_SPECIFIC_URL_SCHEME=syncgram",
        label="fork URL scheme",
    )
    replace_exact(
        r"ci\fastlane\Fastfile",
        'BUNDLE_ID || "app.nicegram"',
        'BUNDLE_ID || "app.syncgram"',
        label="fastlane bundle id",
    )
    for wf in [r".github\workflows\beta.yml", r".github\workflows\master.yml"]:
        replace_exact(wf, "BUNDLE_ID: app.nicegram", "BUNDLE_ID: app.syncgram", label="CI bundle id")

    # 6. Launch screen: Syncgram night instead of the system background.
    replace_exact(
        r"Telegram\Telegram-iOS\Base.lproj\LaunchScreen.xib",
        '<color key="backgroundColor" systemColor="systemBackgroundColor"/>',
        '<color key="backgroundColor" red="0.035294117647" green="0.043137254902" '
        'blue="0.062745098039" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>',
        label="launch background",
    )

    # 7. Remaining user-visible BUILD values: extension names, usage texts, comments.
    replace_regex(
        r"Telegram\BUILD",
        r"<string>([^<]*?)Nicegram([^<]*?)</string>",
        lambda m: "<string>" + m.group(1) + BRAND_NEW + m.group(2) + "</string>",
        label="remaining BUILD string values (extensions, usage texts)",
    )
    replace_regex(
        r"Telegram\BUILD",
        r"Nicegram Rebrand: 'Telegram' changed to 'Nicegram'",
        "Syncgram Rebrand: 'Telegram' changed to 'Syncgram'",
        label="rebrand comments",
    )

    # 7. App icon display names in the theme picker are part of branding only;
    #    asset identifiers stay untouched on purpose.

    print(f"{'[dry-run] ' if dry_run else ''}applied {len(changes)} change(s)")
    for line in changes:
        print("  -", line)


if __name__ == "__main__":
    main()
