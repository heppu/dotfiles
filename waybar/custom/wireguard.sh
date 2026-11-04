#!/bin/sh
# usage: wireguard.sh        print status json for waybar
#        wireguard.sh select pick a config via wofi and toggle it

DIR="$HOME/.config/wireguard"

active() {
	ip -o link show type wireguard 2>/dev/null | awk -F': ' '{print $2}'
}

status() {
	up=$(active | paste -sd, -)
	if [ -n "$up" ]; then
		echo "{\"text\":\"$up 󰌆\", \"class\":\"connected\", \"tooltip\":\"WireGuard: $up\"}"
	else
		echo "{\"text\":\"󰌊\", \"class\":\"disconnected\", \"tooltip\":\"WireGuard: disconnected\"}"
	fi
}

select_cfg() {
	up=$(active)
	choice=$(
		for f in "$DIR"/*.conf; do
			[ -e "$f" ] || continue
			n=$(basename "$f" .conf)
			if echo "$up" | grep -qx "$n"; then echo "● $n"; else echo "  $n"; fi
		done | wofi --dmenu --prompt wireguard
	) || exit 0
	name=${choice#??}
	[ -n "$name" ] || exit 0

	if echo "$up" | grep -qx "$name"; then
		doas -n wg-quick down "$DIR/$name.conf"
	else
		for i in $up; do doas -n wg-quick down "$DIR/$i.conf"; done
		doas -n wg-quick up "$DIR/$name.conf"
	fi
	pkill -RTMIN+8 waybar
}

case "$1" in
	select) select_cfg ;;
	*) status ;;
esac
