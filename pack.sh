#!/bin/bash

## Packs every extension into build/<kind>/<extension>-<version>.zip, such as
## build/modules/mod_hello_monorepo-0.1.0.zip, named like the packages of
## .github/packages.sh. Each is a zip with the manifest at its top, as the
## Joomla installer expects it. The tests/ of an extension stays out of it. The
## version is the <version> of the manifest, and has to be a semantic version,
## like 1.2.3, which Joomla compares to offer updates.

set -euo pipefail

cd "$(dirname "$0")"
rm -rf build

for package in $(.github/packages.sh list); do
    path=$(.github/packages.sh path "$package")
    type=${path%%/*}
    version=$(.github/packages.sh version "$package")
    if [ -z "$version" ]; then
        echo "ERROR: no <version> in the manifest of $path" >&2
        exit 1
    fi
    # https://semver.org: major.minor.patch, with an optional pre-release and build
    if ! [[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$ ]]; then
        echo "ERROR: <version>$version</version> of $path is not a semantic version, like 1.2.3" >&2
        exit 1
    fi
    zip="build/$type/$package-$version.zip"
    mkdir -p "build/$type"
    (cd "$path" && python3 - "$OLDPWD/$zip" <<'PY'
import os
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED) as archive:
    for directory, folders, files in os.walk("."):
        folders[:] = sorted(f for f in folders if (directory, f) != (".", "tests"))
        if directory != ".":
            archive.write(directory, os.path.relpath(directory))
        for file in sorted(files):
            archive.write(os.path.join(directory, file), os.path.relpath(os.path.join(directory, file)))
PY
    )
    echo "$zip"
done
