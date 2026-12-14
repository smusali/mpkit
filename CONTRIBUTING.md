# Contributing

Report reproducible issues with macOS version, architecture, profile, command and sanitized error. Never include credentials, kubeconfig, ADC files, Docker config, internal hostnames or proprietary output.

Edit `profiles/*.tsv` (kind, package, comma-separated executable names or `plugin:NAME`, with `-` for taps). Use official formula names, document caveats, and keep default profiles small. Add tests for changes. Run `bash tests/test.sh` and `bash -n bin/mpkit`; on macOS run `zsh -n lib/shell.zsh`. Prefer read-only detection over guessing or modifying credentials. Shell migrations must preserve user files and include a reversible backup. Keep dependencies minimal.

Test actual package installs separately on disposable Macs; no personal or employer credentials in CI. Review third-party changes and avoid new automatic network calls. Contributions are licensed under MIT.
