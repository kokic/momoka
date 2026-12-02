---
name: momoka
description: Use Momoka via moonx to create and maintain MoonBit modules, fix and format MoonBit code, or install MoonBit toolchains.
---

# Momoka

Run subcommands with `moonx kokic/momoka -- <command>`. Use `--help` after a subcommand to see its options.

## Create or initialize a module

- `new <path>` creates a module in a new directory.
- `init [path]` initializes an existing directory. Omit the path to use `.`.

The module name comes from the username and directory basename. Momoka refuses to overwrite existing files; do not delete them to force initialization.

| Option | Purpose | Fallback if not saved |
| --- | --- | --- |
| `--username`, `-u` | Module owner and repository username | Prompt and save |
| `--license`, `-l` | License identifier | `Apache-2.0` |
| `--host` | Repository hosting domain | `github.com` |
| `--target`, `-t` | Preferred MoonBit target | `native` |

Explicit options override `~/.momoka/preferred.json` for that run. Use `cfg` to edit saved defaults interactively, or `cfg --show` to print them.

In the SeekMoon sandbox, writes outside the module directory are blocked. Pass options to `new` or `init` instead of running `cfg`. Always pass `--username` there to avoid the prompt and home-directory write.

```sh
moonx kokic/momoka -- init ./mod --username alice --license MIT
```

## Fix and format a project

From the project directory, run `moonx kokic/momoka -- fix` without path arguments. It runs `moon fix` and then `moon fmt` for the project. It then recursively finds `.mbtx` scripts and runs the same pair on each script by path. The scan skips `.git`, `.mooncakes`, `_build`, and symlinks. The command stops at the first failure.

## Maintain modules and repositories

`upgrade`, `bump`, and `evol` take module directory paths in the supplied order and default to `.`. They use `moon.work` members when present, and fall back to `moon.mod` only when there is no `moon.work`.

- `upgrade [path...]` updates dependencies to their latest versions.
- `bump [path...]` increments the patch component of `version = "x.y.z"` in `moon.mod`.
- `evol [path...]` upgrades dependencies. If any dependency version changes, it bumps every selected module. It runs `moon check` for all selected modules before staging changes at the repository root. If changes are staged, it commits them as `chore: update dependencies and bump module patch versions`.
  - `--orphan` treats each module as a separate repository. It bumps only modules whose own dependencies changed, continues after failures, and exits with an error if any module failed.
  - `--pr` commits only when dependency versions changed. It creates and pushes `update-dependencies`, opens a draft PR, and checks out `main` after the PR is created.
- `pin [path...]` runs `git add .`, commits `chore: snapshot update`, and runs `git push` in each supplied directory. Omit paths to use `.`.

`evol` and `pin` can include existing local changes in their commits. Review those changes before running either command.

## Install a MoonBit toolchain

- `toolchain <version>` installs a specific version using the official installer.
- `stable` installs the stable release, like `toolchain latest`.
- `nightly` installs the nightly build, like `toolchain nightly`.
