#!/bin/bash

## Tests an extension, named by its folder as in .github/packages.sh, with
## PHPUnit: the universal tests of tests/, which every extension passes, given
## its folder in $PACKAGE, then its own tests of <folder>/tests/. Neither needs
## Joomla.
##
##   ./test.sh mod_<name>|plg_<group>_<element>|tpl_<name>

set -euo pipefail

cd "$(dirname "$0")"

package=${1:-}
[ -n "$package" ] || { echo "usage: ./test.sh <extension>" >&2; exit 1; }
path=$(.github/packages.sh path "$package")
[ -d "$path/tests" ] || { echo "no $path/tests/" >&2; exit 1; }

PACKAGE=$path phpunit --do-not-record-test-run-history tests
phpunit --do-not-record-test-run-history "$path/tests"
echo "$package: ok"
