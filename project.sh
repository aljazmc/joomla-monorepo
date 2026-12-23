#!/bin/bash

## The local Joomla and the tools of joomla-monorepo, in Docker:
##
##   ./project.sh start               start Joomla on http://localhost:8080; the first time
##                                    install it and the extensions, the template as default
##   ./project.sh stop                stop it, keeping the site
##   ./project.sh joomla <command>    run the Joomla CLI, e.g. ./project.sh joomla extension:list
##   ./project.sh lint                php -l, the XML, phpcs and ShellCheck, as the CI does
##   ./project.sh pack                pack the zips into build/ (pack.sh)
##   ./project.sh test <extension>    test an extension: the universal tests of tests/ and
##                                    its own tests (test.sh)
##   ./project.sh check [extension]   lint, test and pack every extension, or one, as the
##                                    release workflow does
##   ./project.sh clean [-n]          remove the containers, the site, database included,
##                                    and build/
##
## JOOMLA_PORT=8081 ./project.sh start uses another port.

set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

PORT=${JOOMLA_PORT:-8080}
export HOST_UID HOST_GID
HOST_UID=$(id -u)
HOST_GID=$(id -g)

compose() {
    docker compose --progress quiet "$@"
}

## joomla <command>: the Joomla CLI, as the owner of the site's files
joomla() {
    compose exec -T -u www-data joomla php cli/joomla.php "$@"
}

## sql <statement>: on the database of the site
sql() {
    compose exec -T db mariadb --user=joomla --password=joomla --batch --skip-column-names joomla -e "$1"
}

tools() {
    compose run --rm -T tools bash -c "$1"
}

start() {
    # the image installs Joomla the first time, healthy once it has
    compose up -d --wait db joomla
    ## the first time, while none of the extensions is installed: install each,
    ## enable the plugins, publish the modules in the sidebar of every page, and
    ## make the first template the default
    local names
    names=$(.github/packages.sh list | sed "s/.*/'&'/" | paste -sd,)
    if [ "$(sql "SELECT COUNT(*) FROM joom_extensions WHERE CONCAT(IF(type = 'plugin', CONCAT('plg_', folder, '_', element), IF(type = 'template', CONCAT('tpl_', element), element))) IN ($names)")" = 0 ]; then
        joomla extension:discover > /dev/null
        joomla extension:discover:install
        sql "UPDATE joom_extensions SET enabled = 1 WHERE type = 'plugin' AND CONCAT('plg_', folder, '_', element) IN ($names);
            INSERT INTO joom_modules (title, position, published, module, access, showtitle, params, client_id, language)
                SELECT name, 'sidebar', 1, element, 1, 0, '{}', 0, '*' FROM joom_extensions
                WHERE type = 'module' AND element IN ($names);
            INSERT INTO joom_modules_menu (moduleid, menuid)
                SELECT id, 0 FROM joom_modules WHERE module IN ($names);"
        local dir
        for dir in templates/tpl_*/; do
            [ -d "$dir" ] || continue
            dir=$(basename "$dir")
            sql "UPDATE joom_template_styles SET home = IF(template = '${dir#tpl_}', '1', '0') WHERE client_id = 0"
            break
        done
    fi
    echo "Joomla: http://localhost:$PORT, administrator: http://localhost:$PORT/administrator (admin, admin-password)"
}

## check [package]: lints every extension of .github/packages.sh, or the one given,
## with php -l and phpcs, tests it, packs them and tests the zip, as the release
## workflow does
check() {
    local packages=() package
    if [ -n "${1:-}" ]; then
        .github/packages.sh path "$1" > /dev/null
        packages=("$1")
    else
        mapfile -t packages < <(.github/packages.sh list)
    fi
    tools ./pack.sh > /dev/null
    for package in "${packages[@]}"; do
        local path zip
        path=$(.github/packages.sh path "$package")
        zip="build/${path%%/*}/$package-$(.github/packages.sh version "$package").zip"
        tools "find '$path' -name '*.php' -print0 | xargs -0 -r -n1 php -l > /dev/null && phpcs '$path' && ./test.sh '$package' > /dev/null && python3 -m zipfile -t '$zip' > /dev/null"
        echo "$package: ok"
    done
}

clean() {

    ## Removes the containers, the site and its database, and the zips of
    ## pack.sh in build/: ./project.sh clean [-n], -n listing them only;
    ## without -n it prints nothing unless something fails. It works in the
    ## repository of this script whichever directory it runs from, and removes
    ## only files git ignores and does not track, so never a committed file, a
    ## secret or the files of an editor.
    local dry=""
    case "${1:-}" in
        "") ;;
        -n | --dry-run) dry=1 ;;
        *)
            echo "usage: ./project.sh clean [-n]" >&2
            exit 1
            ;;
    esac

    local root
    # the folder of this script, which it changed to at the start
    root=$PWD
    cd "$root" || exit 1
    if [[ "$(git rev-parse --show-toplevel 2> /dev/null)" != "$root" ]]; then
        echo "clean: $root is not the root of a git repository, nothing removed" >&2
        exit 1
    fi

    # whole folders, each only if git ignores it and tracks nothing in it
    local folders=(build) folder
    local file

    local remove=()
    for folder in "${folders[@]}"; do
        [[ -e "$folder" ]] || continue
        if ! git check-ignore -q "$folder/"; then
            echo "clean: keeping $folder, git does not ignore it" >&2
        elif [[ -n "$(git ls-files -- "$folder")" ]]; then
            echo "clean: keeping $folder, git tracks files in it" >&2
        else
            remove+=("$folder")
        fi
    done

    if [[ -n "$dry" ]]; then
        if docker info > /dev/null 2>&1; then
            echo "would stop and remove the containers, the site and its database"
        fi
        for file in "${remove[@]}"; do
            echo "would remove $file"
        done
        return 0
    fi

    if docker info > /dev/null 2>&1; then
        docker compose --progress quiet --profile tools down --volumes --remove-orphans
    fi
    for file in "${remove[@]}"; do
        rm -rf -- "$file"
    done

}

case "${1:-}" in
    start) start ;;
    stop) compose stop ;;
    joomla) shift; joomla "$@" ;;
    lint) tools "find modules plugins templates tests -name '*.php' -print0 | xargs -0 -r -n1 php -l && find modules plugins templates -name '*.xml' -print0 | xargs -0 -r -n1 python3 -c 'import sys, xml.etree.ElementTree as e; e.parse(sys.argv[1])' && phpcs && shellcheck pack.sh project.sh test.sh .github/packages.sh" ;;
    test) [ -n "${2:-}" ] || { echo "usage: ./project.sh test <extension>" >&2; exit 1; }
        tools "./test.sh '$2'" ;;
    pack) tools ./pack.sh ;;
    check) check "${2:-}" ;;
    clean) shift; clean "$@" ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac
