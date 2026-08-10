#!/usr/bin/env python3
"""Split the generated project's local packages into two navigator groups.

XcodeGen puts every local package in one flat group (`options.localPackagesGroup`), so the
navigator shows Search and Details alongside Networking and Storage as if they were peers. They
are not: one set is this app's screens, the other is the layers those screens are built from, and
the project should say so at a glance.

This moves every package under Features/ into a group of its own. Run it after `xcodegen generate`
— `generate.sh` does both.
"""

import re
import sys
from pathlib import Path

FEATURES_GROUP_ID = "FEA7000000000000000000F1"
PROJECT = Path(__file__).resolve().parent.parent / "ResortPass.xcodeproj" / "project.pbxproj"


def main() -> int:
    source = PROJECT.read_text()

    # Folder references XcodeGen made for each local package, e.g.
    #   ABC123 /* Search */ = {isa = PBXFileReference; ...; path = Features/Search; ...};
    feature_refs = re.findall(
        r"^\t\t([0-9A-F]{24}) /\* (\w+) \*/ = \{isa = PBXFileReference;[^\n]*path = Features/[^;]+;[^\n]*\};$",
        source,
        re.M,
    )
    if not feature_refs:
        print("no packages under Features/ — nothing to group", file=sys.stderr)
        return 0

    packages_group = re.search(
        r"(\t\t[0-9A-F]{24} /\* Packages \*/ = \{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = \(\n)(.*?)(\t\t\t\);\n\t\t\tpath = Packages;)",
        source,
        re.S,
    )
    if packages_group is None:
        print("could not find the Packages group", file=sys.stderr)
        return 1

    children = packages_group.group(2)
    for identifier, name in feature_refs:
        children = children.replace(f"\t\t\t\t{identifier} /* {name} */,\n", "")
    source = source[: packages_group.start(2)] + children + source[packages_group.end(2) :]

    listed = "".join(f"\t\t\t\t{identifier} /* {name} */,\n" for identifier, name in sorted(feature_refs, key=lambda r: r[1]))
    group = (
        f"\t\t{FEATURES_GROUP_ID} /* Features */ = {{\n"
        f"\t\t\tisa = PBXGroup;\n"
        f"\t\t\tchildren = (\n{listed}"
        f"\t\t\t);\n"
        f"\t\t\tname = Features;\n"
        f"\t\t\tsourceTree = \"<group>\";\n"
        f"\t\t}};\n"
    )
    anchor = re.search(r"^(\t\t[0-9A-F]{24} /\* Packages \*/ = \{\n)", source, re.M)
    source = source[: anchor.start()] + group + source[anchor.start() :]

    # Show Features above Packages in the navigator.
    source = re.sub(
        r"(\t\t\t\t)([0-9A-F]{24} /\* Packages \*/,\n)",
        lambda m: f"{m.group(1)}{FEATURES_GROUP_ID} /* Features */,\n{m.group(1)}{m.group(2)}",
        source,
        count=1,
    )

    PROJECT.write_text(source)
    print(f"grouped {len(feature_refs)} feature packages: {', '.join(sorted(n for _, n in feature_refs))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
