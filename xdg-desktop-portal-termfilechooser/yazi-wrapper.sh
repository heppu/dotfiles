#!/bin/bash
# Wrapper for xdg-desktop-portal-termfilechooser: opens yazi in kitty.
# Args: multiple, directory, save, suggested path, output file, debug.
# Adapted from upstream contrib/yazi-wrapper.sh (absolute coreutils paths dropped for Alpine).

[ "$6" = "1" ] && set -x

multiple="$1"
directory="$2"
save="$3"
path="$4"
out="$5"
cmd="/usr/bin/yazi"

if [ "$save" = "1" ]; then
	TITLE="Save File"
elif [ "$directory" = "1" ]; then
	TITLE="Select Directory"
else
	TITLE="Select File"
fi

quote() {
	echo "'${1//\'/\'\\\'\'}'"
}

termcmd="${TERMCMD:-kitty --class file-picker --title $(quote "$TITLE")}"

cleanup() {
	[ -f "$tmpfile" ] && rm -f "$tmpfile"
	[ "$save" = "1" ] && [ ! -s "$out" ] && rm -f "$path"
}
trap cleanup EXIT HUP INT QUIT ABRT TERM

if [ "$save" = "1" ]; then
	tmpfile=$(mktemp)
	printf '%s' 'xdg-desktop-portal-termfilechooser saving files tutorial

Move/rename this file where you want, then open it (Enter) to confirm.
Quit yazi without opening it to cancel the save.
' >"$path"
	set -- --chooser-file="$(quote "$tmpfile")" "$(quote "$path")"
elif [ "$directory" = "1" ]; then
	# Quit (q) in the wanted directory to select it.
	set -- --cwd-file="$(quote "$out")" "$(quote "$path")"
else
	set -- --chooser-file="$(quote "$out")" "$(quote "$path")"
fi

eval "$termcmd -- $cmd $@"

if [ "$save" = "1" ] && [ -s "$tmpfile" ]; then
	selected_file=$(head -n 1 "$tmpfile")
	if [ -f "$selected_file" ] && grep -qi "^xdg-desktop-portal-termfilechooser saving" "$selected_file"; then
		echo "$selected_file" >"$out"
	fi
fi
