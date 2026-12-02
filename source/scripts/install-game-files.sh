#!/usr/bin/env bash
# Install the game files Diablo 4K needs into the folder the game reads:
#   ~/Library/Application Support/diasurgical/devilution/
# The "Add Game Files" helper in the disk image runs this script; it also works on its own.
#
# Usage:
#   install-game-files.sh folder <path>     copy DIABDAT.MPQ and the Hellfire MPQs found under a folder
#                                           (an installed game, a CD, a copy from another computer)
#   install-game-files.sh gog <setup.exe>   unpack YOUR OWN GOG installer with innoextract (it is not run)
#   install-game-files.sh demo              download the free shareware data (spawn.mpq) from DevilutionX
#   install-game-files.sh russian           download the Russian voice pack (ru.mpq) from DevilutionX
#   install-game-files.sh status            list the installed game files
#
# Environment: DEST overrides the target folder.
# Exit codes: 0 done, 2 no game files found, 3 innoextract missing, 4 download failed,
#             5 no game files but a GOG installer found (its path is printed on stderr),
#             6 the installer could not be unpacked, 64 usage.
set -euo pipefail

DEST="${DEST:-$HOME/Library/Application Support/diasurgical/devilution}"
# DevilutionX's official asset releases; v5 holds the files the game was tested with.
ASSETS="https://github.com/diasurgical/devilutionx-assets/releases/download/v5"
NAMES=(DIABDAT.MPQ hellfire.mpq hfmonk.mpq hfmusic.mpq hfvoice.mpq spawn.mpq ru.mpq)

usage() {
	sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//' >&2
	exit 64
}

size_of() { stat -f %z "$1"; }

# Copy every known game file found under $1 into DEST, keeping the names the game expects.
# "|| true": find fails on unreadable folders such as a USB drive's .Trashes, which must not stop the search.
install_from() {
	local src="$1" name f count=0
	mkdir -p "$DEST"
	for name in "${NAMES[@]}"; do
		f="$(find "$src" -maxdepth 6 -type f -iname "$name" -size +100k 2>/dev/null | head -n 1 || true)"
		[ -n "$f" ] || continue
		count=$((count + 1))
		if [ -f "$DEST/$name" ] && [ "$(size_of "$f")" = "$(size_of "$DEST/$name")" ]; then
			echo "already installed: $name"
		else
			cp "$f" "$DEST/$name.part"
			mv -f "$DEST/$name.part" "$DEST/$name"
			echo "installed: $name"
		fi
	done
	[ "$count" -gt 0 ] && return 0
	f="$(find "$src" -maxdepth 3 -type f -iname 'setup_diablo*.exe' 2>/dev/null | head -n 1 || true)"
	if [ -n "$f" ]; then
		echo "$f" >&2
		exit 5
	fi
	echo "no Diablo game files (DIABDAT.MPQ) under: $src" >&2
	exit 2
}

UNPACK_DIR=""
cleanup() { [ -z "$UNPACK_DIR" ] || rm -rf "$UNPACK_DIR"; }
trap cleanup EXIT

unpack_gog() {
	local exe="$1" inno p
	inno="$(command -v innoextract || true)"
	# Apps started from Finder get a minimal PATH, so look in Homebrew's folders too.
	for p in /opt/homebrew/bin/innoextract /usr/local/bin/innoextract; do
		if [ -z "$inno" ] && [ -x "$p" ]; then inno="$p"; fi
	done
	if [ -z "$inno" ]; then
		echo "innoextract not found: brew install innoextract" >&2
		exit 3
	fi
	UNPACK_DIR="$(mktemp -d)"
	"$inno" -e -p0 -m -d "$UNPACK_DIR" \
		-I /DIABDAT.MPQ \
		-I /hellfire/hellfire.mpq -I /hellfire/hfmonk.mpq -I /hellfire/hfmusic.mpq -I /hellfire/hfvoice.mpq \
		"$exe" >&2 || { echo "could not unpack the installer: $exe" >&2; exit 6; }
	install_from "$UNPACK_DIR"
}

download() {
	local name="$1" size="$2"
	mkdir -p "$DEST"
	if [ -f "$DEST/$name" ] && [ "$(size_of "$DEST/$name")" = "$size" ]; then
		echo "already installed: $name"
		return 0
	fi
	if ! curl -fsSL --retry 2 --connect-timeout 20 -o "$DEST/$name.part" "$ASSETS/$name" ||
		[ "$(size_of "$DEST/$name.part")" != "$size" ]; then
		rm -f "$DEST/$name.part"
		echo "download failed: $ASSETS/$name" >&2
		exit 4
	fi
	mv -f "$DEST/$name.part" "$DEST/$name"
	echo "installed: $name"
}

case "${1:-}" in
folder) [ -d "${2:-}" ] || usage; install_from "$2" ;;
gog) [ -f "${2:-}" ] || usage; unpack_gog "$2" ;;
demo) download spawn.mpq 25448219 ;;
russian) download ru.mpq 34710143 ;;
status)
	for name in "${NAMES[@]}"; do
		[ -f "$DEST/$name" ] && echo "$name $(size_of "$DEST/$name")"
	done
	true
	;;
*) usage ;;
esac
