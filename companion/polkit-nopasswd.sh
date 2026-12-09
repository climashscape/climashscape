#!/usr/bin/env bash
#
# polkit-nopasswd.sh — let members of a group run root commands through pkexec
# without a password prompt.
#
# Why this exists: desktop tools often ship a polkit action of their own
# (timeshift, update-alternatives, ...). Those actions ask for a password every
# time, which stops unattended scripts. `pkexec <program>` falls back to the
# generic action org.freedesktop.policykit.exec when the program has no action of
# its own, so granting that one generic action to a group keeps
# `pkexec bash -c '...'` working with nobody at the keyboard.
#
# Security: this lets every member of the group become root without a password.
# That is the point, and the risk. Keep the group small, and read the rule
# before installing it.
#
# Usage:
#   sudo bash polkit-nopasswd.sh                    install for group "sudo"
#   sudo bash polkit-nopasswd.sh --group wheel      pick another group
#   bash polkit-nopasswd.sh --dry-run               print the rule and warnings, write nothing
#   sudo bash polkit-nopasswd.sh --uninstall        remove the rule
#   sudo bash polkit-nopasswd.sh --file PATH        write to a custom rule file
#
# `--file` must be an absolute path ending in .rules under one of polkit's rule
# directories (/etc/polkit-1/rules.d or /usr/share/polkit-1/rules.d). When
# uninstalling a custom file, pass the same --file path.
#
# The script refuses to overwrite or remove a file that does not carry its own
# marker, so a foreign rule at the target path is left untouched.
#
# License: MIT (see LICENSE-CODE).
#
# Install probes pkexec, getent, the rules directory and the group before
# touching anything, and fails loudly. --dry-run only renders and warns.
#
set -euo pipefail

GROUP=sudo
RULE_DIR=/etc/polkit-1/rules.d
RULE_FILE=
ACTION=install
DRY_RUN=0
MARKER='Installed by polkit-nopasswd.sh'
POLKIT_RULE_DIRS=("/etc/polkit-1/rules.d" "/usr/share/polkit-1/rules.d")

say()  { printf '%s\n' "$*"; }
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

usage() {
  cat <<'EOF'
polkit-nopasswd.sh — let members of a group run root commands through pkexec
without a password prompt.

Usage:
  sudo bash polkit-nopasswd.sh                    install for group "sudo"
  sudo bash polkit-nopasswd.sh --group wheel      pick another group
  bash polkit-nopasswd.sh --dry-run               print the rule and warnings, write nothing
  sudo bash polkit-nopasswd.sh --uninstall        remove the rule
  sudo bash polkit-nopasswd.sh --file PATH        write to a custom rule file

The default rule grants the generic pkexec action to the "sudo" group. Keep the
group small: every member can become root without a password.

--file must be an absolute path ending in .rules under /etc/polkit-1/rules.d or
/usr/share/polkit-1/rules.d. Uninstall with the same --file path. The script
only overwrites or removes a file that carries its own marker.
EOF
}

# An absolute path to this script: pkexec switches the working directory, so a
# relative path stops resolving.
SCRIPT_PATH="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"

root_hint() {
  local hint="pkexec bash $(printf '%q' "$SCRIPT_PATH")"
  [ "$ACTION" = uninstall ] && hint+=" --uninstall"
  [ "$GROUP" != sudo ] && hint+=" --group $(printf '%q' "$GROUP")"
  [ "$RULE_FILE" != "$RULE_DIR/49-pkexec-nopasswd.rules" ] && hint+=" --file $(printf '%q' "$RULE_FILE")"
  printf '%s' "$hint"
}

while [ $# -gt 0 ]; do
  case "$1" in
    -g|--group) GROUP="${2:?--group needs a value}"; shift 2 ;;
    -f|--file)  RULE_FILE="${2:?--file needs a value}"; shift 2 ;;
    --uninstall) ACTION=uninstall; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown argument: $1 (try --help)" ;;
  esac
done

case "$RULE_FILE" in
  "") RULE_FILE="$RULE_DIR/49-pkexec-nopasswd.rules" ;;
  -*) die "--file needs a path, not an option: $RULE_FILE" ;;
  /*) ;;
  *) RULE_FILE="$(pwd)/$RULE_FILE" ;;
esac
TARGET_DIR="$(dirname "$RULE_FILE")"

# Group names are interpolated into a JavaScript string; restrict them.
[[ "$GROUP" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ ]] || die "invalid group name: $GROUP (allowed: [A-Za-z_][A-Za-z0-9_-]*)"

# Refuse targets that polkit will not read, and refuse symlinks/non-files.
validate_target() {
  local d
  case "$RULE_FILE" in
    *.rules) ;;
    *) die "rule file must end in .rules: $RULE_FILE" ;;
  esac
  for d in "${POLKIT_RULE_DIRS[@]}"; do
    [ "$TARGET_DIR" = "$d" ] && return 0
  done
  die "refusing to write outside a polkit rules directory ($RULE_DIR): $RULE_FILE"
}

render_rule() {
  cat <<EOF
// $MARKER — grants the generic pkexec action to the
// "$GROUP" group so unattended scripts can run root commands silently.
// Remove this file (or run the script with --uninstall) to revoke it.
polkit.addRule(function(action, subject) {
    if (action.id === "org.freedesktop.policykit.exec" &&
        subject.isInGroup("$GROUP")) {
        return polkit.Result.YES;
    }
});
EOF
}

validate_target

if [ "$DRY_RUN" -eq 1 ]; then
  if [ -d "$TARGET_DIR" ] && { [ ! -r "$TARGET_DIR" ] || [ ! -x "$TARGET_DIR" ]; }; then
    say "warning: $TARGET_DIR is not readable/searchable as this user; installed-state check may be inconclusive"
  fi
  if [ "$ACTION" = uninstall ]; then
    say "--- dry run: --uninstall would remove $RULE_FILE (nothing touched) ---"
    if [ -f "$RULE_FILE" ] && grep -Fq "$MARKER" "$RULE_FILE"; then
      say "target carries the installer marker"
    elif [ -f "$RULE_FILE" ]; then
      say "WARNING: target does not carry the installer marker; uninstall would refuse"
    else
      say "target does not exist"
    fi
  else
    say "--- dry run: the following would be written to $RULE_FILE ---"
    render_rule
    have pkexec || say "warning: pkexec not found"
    have getent || say "warning: getent not found"
    [ -d "$TARGET_DIR" ] || say "warning: $TARGET_DIR does not exist"
    getent group "$GROUP" >/dev/null 2>&1 || say "warning: group '$GROUP' does not exist here"
  fi
  exit 0
fi

[ "$(id -u)" -eq 0 ] || die "must run as root — try: $(root_hint)"

if [ "$ACTION" = uninstall ]; then
  if [ ! -e "$RULE_FILE" ]; then
    say "nothing to do: $RULE_FILE does not exist"
    exit 0
  fi
  [ -L "$RULE_FILE" ] && die "refusing to remove a symlink: $RULE_FILE"
  [ -f "$RULE_FILE" ] || die "refusing to remove a non-file: $RULE_FILE"
  grep -Fq "$MARKER" "$RULE_FILE" || die "refusing to remove $RULE_FILE: it does not carry the installer marker"
  rm -f "$RULE_FILE"
  say "removed $RULE_FILE — polkit reloads rules automatically"
  for b in "$RULE_FILE".bak.*; do
    [ -e "$b" ] || continue
    say "backup kept: $b (restore manually if it was not created by this script)"
  done
  exit 0
fi

have pkexec || die "pkexec not found — install polkit first"
have getent || die "getent not found — install libc-bin or the equivalent"
[ -d "$TARGET_DIR" ] || die "$TARGET_DIR not found — create it first, or set --file to an existing rules directory"
getent group "$GROUP" >/dev/null || die "group '$GROUP' does not exist here (check: getent group | cut -d: -f1)"
[ -L "$RULE_FILE" ] && die "refusing to overwrite a symlink: $RULE_FILE"
[ -e "$RULE_FILE" ] && [ ! -f "$RULE_FILE" ] && die "target exists and is not a regular file: $RULE_FILE"

say "rule directory   : $TARGET_DIR"
say "target rule file : $RULE_FILE"
say "group granted    : $GROUP"

if [ -f "$RULE_FILE" ]; then
  grep -Fq "$MARKER" "$RULE_FILE" || die "refusing to overwrite $RULE_FILE: it does not carry the installer marker; pick another --file or remove it manually"
fi

if [ -f "$RULE_FILE" ] && diff -q <(render_rule) "$RULE_FILE" >/dev/null 2>&1; then
  if [ "$(stat -c '%a %U:%G' "$RULE_FILE")" = "644 root:root" ]; then
    say "already installed and identical — nothing to do"
    exit 0
  fi
  chmod 644 "$RULE_FILE"
  chown root:root "$RULE_FILE"
  say "content identical; repaired permissions/ownership"
  exit 0
fi

if [ -f "$RULE_FILE" ]; then
  backup="$RULE_FILE.bak.$(date +%Y%m%d%H%M%S)"
  cp -a "$RULE_FILE" "$backup"
  say "existing file backed up to $backup"
fi

tmp="$(mktemp "$TARGET_DIR/.polkit-nopasswd.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
render_rule > "$tmp"
chmod 644 "$tmp"
chown root:root "$tmp"
mv -f "$tmp" "$RULE_FILE"
trap - EXIT
say "installed $RULE_FILE"

cat <<EOF

Verify from a NON-root shell (as the group member, not as root):

    pkexec bash -c 'id -u'      # expect: 0, with no password prompt

If it still prompts, polkit did not match the rule — check that the user is
really in '$GROUP' (id -nG) and that no earlier rule file returns a value first.
EOF
