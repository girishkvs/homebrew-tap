# Homebrew tap

Homebrew packaging for [MCP Pacemaker](https://github.com/girishkvs/mcp-pacemaker), a local MCP process supervisor and transport bridge.

## Install

```sh
brew tap girishkvs/tap
brew install girishkvs/tap/mcp-pacemaker
mcp-pacemaker --version
```

The formula installs the latest npm release from its checksum-pinned archive, using Homebrew `node@24`. Dependencies are installed with `npm ci` from the dependency lock that ships inside the package (`bin/dependency-lock.json`, a copy of the release's `package-lock.json`), so the formula pins one archive and one checksum. Homebrew's cooldown and script restrictions are retained.

Installation adds `mcp-pacemaker` and `mcp-bridge`. It does **not** run setup or create a `brew services` job.

## Updates

The [bump workflow](.github/workflows/bump.yml) checks npm every hour. When npm's `latest` release is newer than the formula, it:

1. requires verified npm provenance from [girishkvs/mcp-pacemaker](https://github.com/girishkvs/mcp-pacemaker), as reported by [deps.dev](https://deps.dev/npm/mcp-pacemaker). It waits for it, and fails the run if there is still none 24 hours after the npm release;
2. writes the new archive URL and checksum to a `bump/<version>` branch;
3. runs the `brew test` workflow on that commit;
4. fast-forwards `main` to the tested commit.

It never moves to an older version and ignores the `legacy` 1.x line. Run `brew update` and `brew upgrade girishkvs/tap/mcp-pacemaker` to pick up a new release.

GitHub turns off scheduled workflows in a public repository after 60 days without activity. To turn it back on, open **Actions**, select **bump formula**, select **Enable workflow**, then select **Run workflow**.

## Tested scope and limits

Every change to this tap runs the [`brew test` workflow](.github/workflows/test.yml) on GitHub-hosted **macOS (ARM64)** and **Ubuntu** runners. It installs from the checksum-pinned archive with the package's locked production dependencies, runs `brew test` (which plans a VS Code connection and checks that no file changes), and removes the package. Style and audit results are reported but do not block.

Configured launchd setup/teardown, physical reboot/login, product upgrades, Node upgrades and Cellar cleanup are **not validated** for this tap. Intel macOS is not qualified.

This tap does not validate upgrading a configured setup, or crash safety across abrupt shutdown or power loss. Changes in each release are listed in the [changelog](https://github.com/girishkvs/mcp-pacemaker/blob/main/CHANGELOG.md).

## Explicit setup

Back up your host configuration and review the [setup guide](https://github.com/girishkvs/mcp-pacemaker#readme) before opting in:

```sh
mcp-pacemaker init
```

The guide for your installed version is also at `$(brew --prefix girishkvs/tap/mcp-pacemaker)/libexec/README.md`. Setup can change host MCP settings, import server definitions and register OS auto-start. It is separate from Homebrew installation.

## Remove

If you configured Pacemaker, review the [removal notes](https://github.com/girishkvs/mcp-pacemaker#uninstall) and run teardown with the installed CLI **before** removing the package:

```sh
mcp-pacemaker uninstall
brew uninstall girishkvs/tap/mcp-pacemaker
```

For an unconfigured install, only the `brew uninstall` command is needed.

Product teardown affects managed bridges beyond a single port. It restores whole available host-file backups, so later edits can be lost. On macOS it unloads auto-start, but the launchd plist can remain. Files without backups and native Claude Code registrations remain unchanged. Do not use teardown for a routine package upgrade. Data under `~/.mcp-pacemaker` is user data, not package payload.

## License

[MIT](LICENSE).
