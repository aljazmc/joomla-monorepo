# joomla-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Joomla: 6](https://img.shields.io/badge/Joomla-6-5091cd?logo=joomla&logoColor=white)](https://www.joomla.org/)
[![PHP: 8.4](https://img.shields.io/badge/PHP-8.4-777bb4?logo=php&logoColor=white)](https://www.php.net/)
[![phpcs: PSR-12](https://img.shields.io/badge/phpcs-PSR--12-5091cd)](https://www.php-fig.org/psr/psr-12/)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#continuous-integration)

A monorepo of Joomla extensions: modules, plugins and templates. Each has its own folder and is packed into the zip format that the Joomla installer takes.

## Repository layout

| Path | Purpose |
| --- | --- |
| [modules/mod_hello_monorepo](modules/mod_hello_monorepo) | A site module that says hello; the template for new modules. |
| [plugins/plg_content_hellomonorepo](plugins/plg_content_hellomonorepo) | A content plugin that replaces `{hello}` in articles; the template for new plugins. |
| [templates/tpl_hello_monorepo](templates/tpl_hello_monorepo) | A minimal site template with three module positions; the template for new templates. |
| `docker-compose.yml`, `project.sh` | A local Joomla site on <http://localhost:8080> with the extensions mounted as they are edited, and the development tools. |
| `pack.sh` | Packs every extension into `build/<kind>/<extension>-<version>.zip`, such as `build/modules/mod_hello_monorepo-0.1.0.zip`. The version must be a semantic version, such as `1.2.3`. |
| `test.sh` | Tests an extension with PHPUnit: the universal tests of `tests/`, then its own tests of `<folder>/tests/`. |
| `tests/` | The universal tests, which every extension passes; they read its folder from `$PACKAGE`. It is not a package. |
| `phpcs.xml.dist` | PSR-12, which Joomla follows, for every extension. |
| `.github/act/ci.yml` | The local continuous integration workflow. |
| `.github/packages.sh` | The packages, their versions and release tags, shared by the local CI and the release workflow. |
| `.github/workflows/publish.yml` | The release workflow. Only its `lint` job (ShellCheck) is active until there is something to release. |

Each extension has a manifest, the XML file at the top of its folder with an `<extension>`: `mod_<name>.xml` for a module, `<element>.xml` for a plugin and `templateDetails.xml` for a template; `pack.sh` reads the version from its `<version>`. Modules and plugins are namespaced and loaded by their `services/provider.php`, as Joomla 6 requires. Each extension has its own PHPUnit tests in `tests/` of its folder, which `pack.sh` and `phpcs` leave out; they need no Joomla, as they test the code that does not depend on it and the files Joomla reads. The universal tests check that the manifest lists every file of the extension, as the installer copies only what it lists. To install a zip, upload it in the Joomla administrator under *System → Install → Extensions*.

## Adding an extension

1. Copy `modules/mod_hello_monorepo` to `modules/mod_<name>`, `plugins/plg_content_hellomonorepo` to `plugins/plg_<group>_<element>`, or `templates/tpl_hello_monorepo` to `templates/tpl_<name>`, and rename the manifest. Choose a name that no extension in the [Joomla Extensions Directory](https://extensions.joomla.org) uses.
2. Update the manifest (the name, the description, `<version>` and `<namespace>`), and the PHP namespace of `src/` and `services/provider.php`.
3. Add the folder to `x-joomla-volumes` in `docker-compose.yml`, where Joomla keeps the extension: `modules/mod_<name>`, `plugins/<group>/<element>` or `templates/<name>`. Run `./project.sh start` again, then `./project.sh joomla extension:discover` and `./project.sh joomla extension:discover:install`, and enable it in the administrator.

## Local Joomla

Docker is the only requirement: Joomla, MariaDB and the tools all run in containers. Joomla runs in the official `joomla` image, which installs the site the first time; the tools container uses `aljazmc/actions-debian`, the same image as the CI, pinned by tag and digest.

```sh
./project.sh start                     # start Joomla on http://localhost:8080; administrator at /administrator (admin, admin-password)
./project.sh joomla extension:list     # run any command of the Joomla CLI
./project.sh lint                      # run php -l, the XML check, phpcs and ShellCheck, as the CI does
./project.sh pack                      # pack the zips into build/
./project.sh test <extension>          # test an extension
./project.sh check [extension]         # lint, test and pack every extension, or one, as the release workflow does
./project.sh stop                      # stop the site, keeping its data
./project.sh clean [-n]                # remove the site, including its database, and build/ (-n only lists them)
```

The first `start` installs Joomla and every extension, enables the plugins, publishes the modules in the `sidebar` position of every page, and makes the first template the default; subsequent runs leave the site as it is. Each extension folder is mounted into Joomla individually, so changes appear on the next page reload. To use another port, set `JOOMLA_PORT`, for example `JOOMLA_PORT=8081 ./project.sh start`. To apply the fixes phpcs can make automatically, run `docker compose run --rm tools phpcbf`.

`clean` removes only files that git ignores and does not track, so it never touches a committed file or a secret. It works from any directory and prints nothing unless something fails.

## Continuous integration

The CI runs locally only, with [act](https://github.com/nektos/act):

```sh
gh act --trust-project-actrc
```

act reads `.actrc`, which runs `.github/act/ci.yml` in `aljazmc/actions-debian`. Without `--trust-project-actrc`, act ignores the container options in `.actrc`, which mount the output volume. The workflow checks the PHP syntax and the XML files, lints with phpcs and ShellCheck, runs the tests of every extension, packs them, and copies the zips to the `joomla-monorepo-ci` Docker volume, under `build/`.

## Naming conventions

An extension's folder is the name Joomla gives it, in snake case: `mod_<name>` for a module, `plg_<group>_<element>` for a plugin and `tpl_<name>` for a template, so the names stay unique across the kinds. Its `<version>` is a semantic version, which `pack.sh` checks. The package is named by its folder: it is tagged `<extension>-v<version>`, and its file is `<extension>-<version>.zip`, with the manifest at the top: for example, `mod_hello_monorepo-v0.1.0` and `mod_hello_monorepo-0.1.0.zip`. PHP namespaces start with `Monorepo\Module\<Name>` or `Monorepo\Plugin\<Group>\<Element>`.

## Releases

Each extension is a package of its own: it is tested, versioned and released independently, while the tooling at the root is shared. `.github/packages.sh` defines the packages, versioned by the `<version>` of their manifest, for the local CI and the release workflow alike:

```sh
.github/packages.sh list                    # the packages
.github/packages.sh tag mod_hello_monorepo  # its release tag, mod_hello_monorepo-v0.1.0
.github/packages.sh unreleased              # the packages whose version has no release yet
```

`.github/workflows/publish.yml` releases on every push to `main`: each package whose version has no tag `<extension>-v<version>` yet is linted, tested and packed, and released on GitHub with that tag, its `.zip`, and the commits since its previous release as notes. The Joomla Extensions Directory has no API to publish to; an extension is listed there once, by hand, with a link to the GitHub releases. Raising a package's version is therefore what releases it; a package that changed without a new version only produces a warning. A failed job can be rerun, as it keeps the release of its first run. To run the same checks locally, before raising a version or at any other time, use `./project.sh check`, or `./project.sh check <extension>` for one package.

The workflow stays commented out until there is something to release, except for its `lint` job, which runs ShellCheck on every push to `main`. To enable it, remove the `# ` at the start of the remaining lines.

## GitHub workflows

`.github/workflows/` contains the equivalent workflows for GitHub, running on `ubuntu-latest`. They stay commented out until there is something to release, except for these checks:

- the XML check and ShellCheck in `ci.yml`, on every push and pull request;
- the `lint` job in `publish.yml`, which runs ShellCheck on every push to `main`;
- the `lint` job in `updates.yml`, which runs ShellCheck every Monday.

Once enabled, `ci.yml` lints, tests and packs on every push and pull request; `updates.yml` checks every Monday whether a newer Joomla has been released than the local site runs; and `publish.yml` releases the extensions, as described under [Releases](#releases).

## License

Released under the [MIT License](LICENSE).
