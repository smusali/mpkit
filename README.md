# mpkit

A repairable macOS workstation toolkit for platform engineers, SREs and cloud-native developers. Install GCP, Kubernetes, Pulumi and optional infrastructure tools without replacing your dotfiles or silently logging into a cloud account.

**Status: v0.1.0, experimental.** macOS 13+ is the intended minimum (individual Homebrew packages may require newer releases); Apple Silicon and Intel are intended targets. The shell scripts are compatible with macOS Bash 3.2. Package availability and the complete install have not yet been proven on both architectures. See [validation](docs/VALIDATION.md).

## Quick start

Install Apple's Command Line Tools if needed (wait for the installer to finish):

```sh
xcode-select --install
```

Install Homebrew if absent. Review its [official installation instructions](https://brew.sh/) before running its installer. For a fresh terminal, initialize the correct architecture's brew using the installer-provided instructions. Typically:

```sh
# Apple Silicon (use /usr/local/bin/brew on Intel instead):
eval "$(/opt/homebrew/bin/brew shellenv)"
```

Persist that exact `eval` in `~/.zprofile` if not already present. Do not install a second Homebrew under Rosetta accidentally. On a managed Mac, follow IT policy.

Once published, clone `https://github.com/smusali/mpkit.git` (or your fork). If using the source archive, extract it instead. From the checkout:

```sh
./bin/mpkit plan
./bin/mpkit install
./bin/mpkit shell
./bin/mpkit gke-plugin
exec zsh -l
# In your new shell, from the checkout:
./bin/mpkit doctor
```

`install` is package-only. `shell` changes only a small managed source block plus its own config file, and backs up the existing startup file before changes. `gke-plugin` installs a Google SDK component, not a cluster. No login, background service, cloud resource, macOS preference, or Docker context is changed by the default flow. Homebrew itself may install dependencies and request permission for some packages.

### Run `mpkit` from any directory (optional)

Keep this checkout in a stable directory. To use the CLI without typing `./bin/`, add its **bin directory** to your PATH. From the checkout, print the configuration line:

```sh
printf 'export PATH="%s:$PATH"\n' "$PWD/bin"
```

Review and add the printed line once to your `~/.zshrc` (if the checkout path contains shell-special characters, quote it appropriately). Open a new shell and run `mpkit help`. Do not copy or symlink only the executable: it locates its profiles and shell integration relative to its own path.

### Recover a partially configured terminal

If your terminal reports `command not found: zoxide`, `direnv` or `bat` at startup, or if `cat` has been aliased to an unavailable `bat`:

```sh
/bin/cat ~/.zshrc
unalias cat 2>/dev/null || true
./bin/mpkit install core
./bin/mpkit doctor core
# Review your startup file first; exact matching legacy lines will be removed.
./bin/mpkit repair
exec zsh -l
```

`repair` targets only exact lines from the earlier setup guide, including the unsafe native `cat` alias, not arbitrary similar commands. It is a line-based migration, not a Zsh parser; review first if those lines occur inside a here-document, function or conditional. `bcat` is an optional replacement alias; native `cat` remains intact. The script validates candidate syntax and saves a backup. If your dotfiles are symlinked/managed by another tool, manually source `lib/shell.zsh` (or copy it into your own dotfile manager) rather than using `shell` or `repair`.

## Profiles

| Profile | Contents | Default? |
|---|---|---|
| core | Git/GitHub, JSON/YAML, shell and terminal productivity | Yes |
| gcp | Google Cloud CLI | Yes |
| kubernetes | kubectl, Helm, K9s, context/namespace tools, Stern, validation, Krew | Yes |
| iac | Pulumi | Yes |
| gitops | Argo CD, Flux, Skaffold | No |
| containers | Colima, Docker CLI, Compose, Buildx, Kind, image inspection | No |
| legacy-iac | Terraform, OpenTofu, Terragrunt, lint, docs, cost tools | No |
| security | SOPS, age, Cosign, Trivy, Gitleaks, Syft, Grype | No |
| network | HTTP, gRPC, WebSocket, DNS and network debugging | No |
| runtimes | mise, uv; install project-specific runtimes separately | No |
| data | PostgreSQL, Redis, MySQL, MongoDB, Kafka, NATS clients | No |

```sh
./bin/mpkit profiles
./bin/mpkit plan containers security runtimes
./bin/mpkit install containers security runtimes
./bin/mpkit docker-plugins
./bin/mpkit doctor containers security runtimes
./bin/mpkit brewfile all > Brewfile.local
# Or install all profiles, after reviewing plan:
./bin/mpkit plan all
./bin/mpkit install all
```

Profiles can be combined explicitly; naming any profiles replaces the default selection. `all` must be used alone. `plan` and `brewfile` work without Homebrew and do not write files. `brewfile` generates declarative input compatible with Homebrew Bundle, rather than inventing a package manager.

## Safety and scope

- Existing packages are not intentionally upgraded (`brew bundle --no-upgrade`; auto-update disabled during installation). Homebrew may still update dependencies or repair broken linkages. Do not interpret this as a version lock.
- Profile failures are reported and subsequent profiles are attempted. Rerun after fixing the reported failure. Nothing is automatically uninstalled or cleaned up.
- Shell modifications require an explicit command. Only regular startup files are modified; malformed/duplicate managed markers and symlinked files are refused. Existing unrelated content is retained; line endings may be normalized. The managed shell file is project-owned and defines the documented optional aliases; if you have aliases with those names, source a customized copy instead. Backups may contain secrets already present in your dotfiles; keep them local.
- Doctor checks command resolution in the invoking environment, known legacy snippets, syntax, and selected Docker CLI plugins. It never authenticates or queries a cloud API. It does **not** establish production readiness, check authorization, or verify all versions, services or package provenance. A binary on PATH can come from another installer. Run from a normal new terminal after configuring PATH.
- Docker plugin linking preserves existing paths, including broken symlinks; inspect and repair conflicting paths manually. It does not modify Docker JSON config.
- No telemetry, no automatic secret creation, no remote script piping by this project, no hidden login or cluster mutation. Upstream installers and tools have their own behavior and telemetry settings.
- For team use, maintain approved package versions in project configs or a separately managed environment. Use `kubectl` within one minor version of the API server. Do not let workstation tooling override project pins.

## Migrating from the earlier development snapshot

If you previously used the pre-rename snapshot to configure your shell, run its `unhook` command from that checkout before running `mpkit shell` or `mpkit repair`. The new name uses its own managed markers and configuration directory. Do not delete your earlier backups. No automatic migration of old markers or settings is performed.

## Unhook or roll back

```sh
./bin/mpkit unhook
exec zsh -l
```

Unhook removes only the managed source block and leaves packages, backups and the managed shell file intact. It does not restore legacy lines removed by repair. To restore a pre-change startup file, inspect and copy the exact backup reported by `mpkit`, for example `cp -p ~/.zshrc.mpkit-backup.XXXXXXXX ~/.zshrc` (replace suffix). Review subsequent edits before restoring. Package changes are not transactional; uninstall selectively using Homebrew if necessary.

## Documentation

- [Operational guide: GCP, GKE, Pulumi, Docker, runtimes and maintenance](docs/OPERATIONS.md)
- [Design and market research](docs/RESEARCH.md)
- [Validation and known limitations](docs/VALIDATION.md)
- [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [MIT license](LICENSE)

## Roadmap

1. Real clean-machine and partial-install testing on both macOS architectures; package catalog checks.
2. Structured doctor output and actionable repair plans for shadowed binaries and version mismatches.
3. Project-local tool compatibility manifests and optional, read-only GKE readiness checks with explicit consent.
4. Better shell migration preview/diff and support for user-managed dotfiles without rewriting them.

No claims of market uniqueness, enterprise production readiness or fully reproducible versions are made. This project is deliberately a small, inspectable layer over proven tools.
