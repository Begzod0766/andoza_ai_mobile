#!/usr/bin/env python3
"""Switch the Release build configurations to manual distribution signing.

Used only by CI (.github/workflows/ios.yml) right before `flutter build ipa`.
The committed project keeps Xcode's automatic signing, so local builds and the
simulator are unaffected; a runner has no Apple account, so it must sign
manually with the installed "Apple Distribution" certificate and App Store
profiles.

Usage:
  set_release_signing.py <project.pbxproj> <team_id> \
      <bundle_id>=<profile name> [<bundle_id>=<profile name> ...]

Every Release XCBuildConfiguration whose PRODUCT_BUNDLE_IDENTIFIER matches one
of the given bundle ids gets CODE_SIGN_STYLE = Manual, the distribution
identity, the profile and the team. Fails if a bundle id is not found, so a
renamed target cannot silently ship unsigned.
"""

import re
import sys

IDENTITY = "Apple Distribution"


def quote(value: str) -> str:
    if re.fullmatch(r"[A-Za-z0-9_./]+", value):
        return value
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


def set_key(body: str, key: str, value: str, indent: str) -> str:
    """Replace `key = ...;` in a buildSettings body, or add it at the top."""
    line = f"{indent}{quote(key)} = {quote(value)};\n"
    pattern = re.compile(rf"^{re.escape(indent)}{re.escape(quote(key))} = [^\n]*;\n", re.M)
    if pattern.search(body):
        return pattern.sub(lambda _: line, body, count=1)
    return line + body


def main(argv: list[str]) -> int:
    if len(argv) < 4:
        print(__doc__, file=sys.stderr)
        return 2
    path, team = argv[1], argv[2]
    wanted = dict(arg.split("=", 1) for arg in argv[3:])

    text = open(path, encoding="utf-8").read()
    block_re = re.compile(
        r"(\t\t[0-9A-F]{24} /\* Release \*/ = \{\n"
        r"\t\t\tisa = XCBuildConfiguration;\n"
        r"(?:\t\t\t[^\n]*\n)*?"
        r"\t\t\tbuildSettings = \{\n)"
        r"(.*?)"
        r"(\t\t\t\};\n\t\t\tname = Release;\n)",
        re.S,
    )

    found: set[str] = set()

    def patch(match: re.Match) -> str:
        head, body, tail = match.groups()
        bid = re.search(r"^\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = ([^;]+);", body, re.M)
        if not bid:
            return match.group(0)
        bundle = bid.group(1).strip('"')
        if bundle not in wanted:
            return match.group(0)
        found.add(bundle)
        indent = "\t\t\t\t"
        body = set_key(body, "CODE_SIGN_STYLE", "Manual", indent)
        body = set_key(body, "CODE_SIGN_IDENTITY", IDENTITY, indent)
        body = set_key(body, "CODE_SIGN_IDENTITY[sdk=iphoneos*]", IDENTITY, indent)
        body = set_key(body, "DEVELOPMENT_TEAM", team, indent)
        body = set_key(body, "PROVISIONING_PROFILE_SPECIFIER", wanted[bundle], indent)
        return head + body + tail

    text = block_re.sub(patch, text)
    missing = set(wanted) - found
    if missing:
        print(f"No Release configuration for: {', '.join(sorted(missing))}", file=sys.stderr)
        return 1
    open(path, "w", encoding="utf-8").write(text)
    print(f"Manual Release signing set for {len(found)} target(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
