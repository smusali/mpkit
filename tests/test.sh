#!/bin/bash
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
MPKIT="$ROOT/bin/mpkit"
T=$(mktemp -d "${TMPDIR:-/tmp}/mpkit-test.XXXXXXXX")
trap 'rm -rf "$T"' EXIT
export HOME="$T/home" ZDOTDIR="$T/home"
mkdir -p "$HOME" "$T/bin" "$T/prefix"
export MPKIT_TEST_LOG="$T/brew.log" MPKIT_TEST_PREFIX="$T/prefix"
export PATH="$T/bin:$PATH"
pass() { printf 'PASS %s\n' "$*"; }
fail() { printf 'FAIL %s\n' "$*" >&2; exit 1; }
# Verify every manifest and that generation preserves unique package entries.
bash -n "$MPKIT"
[ "$("$MPKIT" --version)" = "mpkit 0.1.0" ]
"$MPKIT" help | grep -q "Usage: mpkit"
for f in "$ROOT"/profiles/*.tsv; do
    awk -F '\t' '$1 !~ /^#/ {if (NF!=3 || $1 !~ /^(brew|cask|tap)$/ || $2 !~ /^[a-zA-Z0-9@._\/-]+$/ || $3 !~ /^[a-zA-Z0-9@._,:-]+$/) exit 1; n++} END {if (!n) exit 1}' "$f"
done
"$MPKIT" brewfile all > "$T/all"
[ "$(sort "$T/all" | uniq -d | wc -l | tr -d ' ')" = 0 ]
[ "$(grep -c '^cask "gcloud-cli"$' "$T/all")" = 1 ]
"$MPKIT" brewfile core core > "$T/duplicate"
"$MPKIT" brewfile core > "$T/core"
cmp "$T/core" "$T/duplicate"
"$MPKIT" plan > "$T/plan"
grep -q 'kubernetes-cli' "$T/plan"; grep -q 'pulumi' "$T/plan"
! grep -q 'colima' "$T/plan" || fail 'optional default'
for bad in '../core' 'core gcp' ''; do
    if "$MPKIT" plan "$bad" >/dev/null 2>&1; then fail 'invalid profile accepted'; fi
done
if "$MPKIT" plan all core >/dev/null 2>&1; then fail 'mixed all accepted'; fi
[ -z "$(ls -A "$HOME")" ]
pass 'manifest validation, default scope, duplicate and invalid profile handling, read-only plan'
# Mock platform and brew to exercise installer without installing anything.
cat > "$T/bin/uname" <<'MOCK'
#!/bin/bash
case "${1:-}" in -s) echo Darwin;; -m) echo arm64;; *) echo Darwin;; esac
MOCK
cat > "$T/bin/id" <<'MOCK'
#!/bin/bash
if [ "${1:-}" = -u ]; then echo 501; else /usr/bin/id "$@"; fi
MOCK
cat > "$T/bin/brew" <<'MOCK'
#!/bin/bash
set -eu
if [ "$1" = --prefix ]; then printf '%s\n' "$MPKIT_TEST_PREFIX"; exit; fi
printf '%s\n' "$*" >> "$MPKIT_TEST_LOG"
case "$*" in
    'bundle check '*) [ "${MOCK_CHECK_OK:-0}" = 1 ]; exit;;
    'bundle --no-upgrade '*)
        [ "${HOMEBREW_NO_AUTO_UPDATE:-}" = 1 ] || exit 9
        f=${3#--file=}
        if [ "${MOCK_FAIL_GCP:-0}" = 1 ] && grep -q 'gcloud-cli' "$f"; then exit 1; fi
        exit 0;;
    *) exit 7;;
esac
MOCK
chmod +x "$T/bin/"*
MOCK_CHECK_OK=1 "$MPKIT" install core > "$T/install"
! grep -q '^bundle --no-upgrade' "$MPKIT_TEST_LOG" || fail 'satisfied bundle was installed'
: > "$MPKIT_TEST_LOG"
"$MPKIT" install core gcp > "$T/install"
[ "$(grep -c '^bundle --no-upgrade' "$MPKIT_TEST_LOG")" = 2 ]
: > "$MPKIT_TEST_LOG"
if MOCK_FAIL_GCP=1 "$MPKIT" install gcp iac > "$T/install" 2>&1; then fail 'failure not propagated'; fi
[ "$(grep -c '^bundle --no-upgrade' "$MPKIT_TEST_LOG")" = 2 ]
grep -q 'FAILED profile: gcp' "$T/install"
pass 'mock install skips satisfied profiles, uses no-upgrade and continues after failure'
# The exact line filter is checked by doctor on a fixture, even without zsh on Linux.
cat > "$HOME/.zshrc" <<'LEGACY'
export MY_SETTING=keep
alias cat='bat --paging=never'
eval "$(zoxide init zsh)"
eval "$(direnv hook zsh)"
source <(fzf --zsh)
export PATH="$(brew --prefix libpq)/bin:$PATH"
LEGACY
cp "$HOME/.zshrc" "$T/original"
if [ -x /bin/zsh ]; then
    /bin/zsh -n "$ROOT/lib/shell.zsh"
    if "$MPKIT" doctor core > "$T/doctor" 2>&1; then fail 'doctor did not flag legacy'; fi
    grep -q '5 known legacy shell line' "$T/doctor"
    "$MPKIT" repair
    grep -q '^export MY_SETTING=keep$' "$HOME/.zshrc"
    ! grep -q '^alias cat=' "$HOME/.zshrc" || fail 'native cat alias retained'
    [ "$(grep -c '^# >>> mpkit >>>$' "$HOME/.zshrc")" = 1 ]
    backup=$(find "$HOME" -name '.zshrc.mpkit-backup.*' | head -1)
    cmp "$backup" "$T/original"
    cp "$HOME/.zshrc" "$T/repaired"
    "$MPKIT" repair
    cmp "$T/repaired" "$HOME/.zshrc"
    [ "$(find "$HOME" -name '.zshrc.mpkit-backup.*' | wc -l | tr -d ' ')" = 1 ]
    # Source only the controlled file with a restricted PATH to exercise missing dependencies.
    PATH=/usr/bin:/bin /bin/zsh -f -c 'source "$HOME/.config/mpkit/shell.zsh"; [[ "$(whence -w cat)" != *alias* ]]' > "$T/shell.out" 2> "$T/shell.err"
    [ ! -s "$T/shell.err" ]
    "$MPKIT" unhook
    grep -q '^export MY_SETTING=keep$' "$HOME/.zshrc"
    ! grep -q 'mpkit' "$HOME/.zshrc" || fail 'managed block retained'
    printf '%s\n' '# >>> mpkit >>>' >> "$HOME/.zshrc"
    cp "$HOME/.zshrc" "$T/malformed"
    if "$MPKIT" shell > /dev/null 2>&1; then fail 'accepted malformed marker'; fi
    cmp "$HOME/.zshrc" "$T/malformed"
    rm "$HOME/.zshrc"
    ln -s "$T/original" "$HOME/.zshrc"
    if "$MPKIT" repair > /dev/null 2>&1; then fail 'symlink accepted'; fi
    [ -L "$HOME/.zshrc" ]
    pass 'macOS zsh repair, backups, idempotence, absent hooks, unhook and refusal cases'
else
    printf 'SKIP zsh integration fixtures: /bin/zsh unavailable\n'
fi
printf 'All applicable test groups passed.\n'
