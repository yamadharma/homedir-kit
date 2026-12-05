#!/usr/bin/env bash
# homedir-kit installer: symlinks scripts into ~/.local/bin,
# links systemd user units, creates state dir.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
STATE_DIR="$HOME/.local/state"
SYSTEMD_DIR="$HOME/.config/systemd/user"

usage() {
	echo "Usage: $0 [install|uninstall]"
	exit 1
}

link_bin() {
	mkdir -p "$BIN_DIR"
	for src in "$REPO_DIR"/bin/*; do
		[ -e "$src" ] || continue
		name="$(basename "$src")"
		chmod +x "$src"
		ln -sfn "$src" "$BIN_DIR/$name"
		echo "linked  $BIN_DIR/$name -> $src"
	done
}

link_units() {
	mkdir -p "$SYSTEMD_DIR"
	for src in "$REPO_DIR"/systemd/*.service "$REPO_DIR"/systemd/*.timer; do
		[ -e "$src" ] || continue
		name="$(basename "$src")"
		ln -sfn "$src" "$SYSTEMD_DIR/$name"
		echo "linked  $SYSTEMD_DIR/$name -> $src"
	done
	systemctl --user daemon-reload
}

case "${1:-install}" in
install)
	mkdir -p "$STATE_DIR"
	link_bin
	link_units
	echo "Done. Check PATH contains: $BIN_DIR"
	;;
uninstall)
	for src in "$REPO_DIR"/bin/*; do
		[ -e "$src" ] || continue
		rm -f "$BIN_DIR/$(basename "$src")"
	done
	for src in "$REPO_DIR"/systemd/*; do
		[ -e "$src" ] || continue
		rm -f "$SYSTEMD_DIR/$(basename "$src")"
	done
	systemctl --user daemon-reload
	echo "Uninstalled. $STATE_DIR (logs, locks) left in place."
	;;
*)
	usage
	;;
esac
