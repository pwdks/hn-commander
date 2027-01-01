#!/usr/bin/env bash
# hn-commander installer (macOS / Linux / Git Bash)
#   install:   curl -fsSL https://raw.githubusercontent.com/pwdks/hn-commander/main/install.sh | bash
#   uninstall: curl -fsSL https://raw.githubusercontent.com/pwdks/hn-commander/main/install.sh | bash -s -- --uninstall
set -eu

REPO="pwdks/hn-commander"
BRANCH="${HN_BRANCH:-main}"
HN_HOME="${HN_HOME:-$HOME/.hn-commander}"
SKILLS="hn-setup hn-mod-role"
SKILL_DIRS="$HOME/.claude/skills $HOME/.agents/skills"   # Claude Code, Codex

say() { printf '%s\n' "$*"; }

# the hn-commander command: one marked PATH line in the shell startup file
PATH_MARK="# hn-commander:path"
PATH_LINE="export PATH=\"\$PATH:$HN_HOME/bin\" $PATH_MARK"

shell_rc() {   # startup file of the login shell (empty: unknown shell)
  case "${SHELL:-}" in
    */zsh) say "${ZDOTDIR:-$HOME}/.zshrc" ;;
    */bash|*/bash.exe)
      if [ "$(uname -s)" != "Darwin" ]; then say "$HOME/.bashrc"   # macOS terminals open login shells
      elif [ ! -f "$HOME/.bash_profile" ] && [ -f "$HOME/.profile" ]; then say "$HOME/.profile"
      else say "$HOME/.bash_profile"; fi ;;
  esac
}

remove_path_line() {   # $1: file. Written in place so that a symlinked dotfile stays a symlink
  { [ -f "$1" ] && grep -qF "$PATH_MARK" "$1"; } || return 0
  t="$(mktemp)"; awk -v m="$PATH_MARK" '!index($0, m)' "$1" > "$t" && cat "$t" > "$1"; rm -f "$t"
}

if [ "${1:-}" = "--uninstall" ]; then
  for d in $SKILL_DIRS; do for s in $SKILLS; do rm -rf "$d/$s"; done; done
  rm -rf "$HN_HOME"
  for f in "${ZDOTDIR:-$HOME}/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile"; do remove_path_line "$f"; done
  x="${CODEX_HOME:-$HOME/.codex}/AGENTS.md"   # remove only the language block that hn-commander added
  if [ -f "$x" ] && grep -q '<!-- hn-commander:lang -->' "$x"; then
    awk '/<!-- hn-commander:lang -->/ { skip = 1; next } /<!-- hn-commander:lang-end -->/ { skip = 0; next } !skip { print }' "$x" > "$x.tmp" && mv "$x.tmp" "$x"
  fi
  say "hn-commander removed. (Project files such as .harness/ were not touched.)"
  exit 0
fi

for c in curl tar; do command -v "$c" >/dev/null 2>&1 || { say "error: '$c' is required"; exit 1; }; done

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
say "Downloading $REPO ($BRANCH)..."
curl -fsSL "https://codeload.github.com/$REPO/tar.gz/refs/heads/$BRANCH" | tar -xz -C "$tmp"
src="$(find "$tmp" -mindepth 1 -maxdepth 1 -type d | head -1)"
[ -f "$src/harness/bin/hn.sh" ] || { say "error: unexpected archive layout"; exit 1; }

projects=""   # projects set up with hn-commander (kept across updates)
[ -f "$HN_HOME/projects.txt" ] && projects="$(cat "$HN_HOME/projects.txt")"
rm -rf "$HN_HOME"; mkdir -p "$(dirname "$HN_HOME")"; mv "$src" "$HN_HOME"
[ -n "$projects" ] && printf '%s\n' "$projects" > "$HN_HOME/projects.txt"
chmod +x "$HN_HOME/harness/bin/hn.sh" "$HN_HOME/bin/hn-commander"

rc="$(shell_rc)"; path_note="  (open a new terminal first)"
if [ -z "$rc" ]; then path_note="  (add $HN_HOME/bin to your PATH)"
elif grep -qxF "$PATH_LINE" "$rc" 2>/dev/null; then path_note=""
elif [ -e "$rc" ] && [ ! -w "$rc" ]; then path_note="  (could not write $rc: add $HN_HOME/bin to your PATH)"
else
  remove_path_line "$rc"
  if [ -s "$rc" ] && [ -n "$(tail -c 1 "$rc")" ]; then echo >> "$rc"; fi   # the last line had no newline
  say "$PATH_LINE" >> "$rc"
fi

for d in $SKILL_DIRS; do
  for s in $SKILLS; do mkdir -p "$d/$s"; cp "$HN_HOME/skills/$s/SKILL.md" "$d/$s/SKILL.md"; done
done

say ""
say "hn-commander $(cat "$HN_HOME/VERSION") installed -> $HN_HOME"
say "  Claude Code : /hn-setup , /hn-mod-role"
say "  Codex       : \$hn-setup , \$hn-mod-role"
say "  Terminal    : hn-commander --version , --update$path_note"
say ""
for c in claude codex git; do
  if command -v "$c" >/dev/null 2>&1; then say "  [ok]      $c"; else say "  [missing] $c  (needed only if you use it)"; fi
done
say ""
say "Updating projects:"
bash "$HN_HOME/harness/bin/hn.sh" update-all || true
say ""
say "Restart Claude Code / Codex. New project: open its folder and run /hn-setup (Codex: \$hn-setup)."
