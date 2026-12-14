# Validation status — initial development snapshot

## Executed locally

Renamed snapshot revalidated December 13, 2026.

The development environment is Linux, not macOS. The following checks completed successfully:

- `bash -n bin/mpkit` and `bash -n tests/test.sh`.
- `bash tests/test.sh`: CLI help and version, manifest structure, default selection, profile deduplication, invalid argument rejection, read-only plan, mocked Homebrew no-upgrade handling, satisfied-profile skip, and continued installation after a failed profile.
- Generated full Brewfile parses as Ruby (`ruby -c`). This does not check every package's availability.

The Zsh-specific fixture group was skipped because `/bin/zsh` was unavailable. The workflow includes macOS fixture coverage but has not run on GitHub. No actual Homebrew packages, GCP credentials, GKE clusters, Pulumi stacks or Docker daemons were installed/used during development.

## Before promoting beyond experimental status

1. Run CI on GitHub; review actual macOS fixture results.
2. On a disposable, clean Apple Silicon Mac, complete the quick start and a second install. Confirm no startup errors with a new login shell and confirm all selected commands.
3. Repeat on a supported Intel Mac if Intel support is required. Verify architecture-sensitive package availability and avoid mixing Rosetta Homebrew installations.
4. Test an interrupted installation, existing dotfile backup/restore, a nonstandard ZDOTDIR, and custom aliases. Review shell migrations manually if exact legacy lines appear in compound syntax or here-documents.
5. Test optional containers, Docker plugin discovery, runtime activation, and data clients; use test accounts and disposable infrastructure only for manual cloud connectivity checks.
6. Check supported package names and versions against the current Homebrew catalog and actual project constraints. No claim is made that all 79 package entries will be available on every macOS release or architecture.

Do not use CI success as evidence of a fully tested real-machine installation. The doctor is a local command-resolution and known-shell-snippet check, not a full compatibility, security or access assessment.
