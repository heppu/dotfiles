#!/bin/sh

pkgs=$(flatpak remote-ls --updates --columns=application 2>/dev/null | sed '/^$/d')
pkg_count=$(printf "%s\n" "$pkgs" | sed "/^$/d" | wc -l)
pkg_list=$(printf '%s' "$pkgs" | sed ':a;N;$!ba;s/\n/\\r/g')

class=; [ "$pkg_count" -gt 0 ] && class=update

echo "{\"text\":\"$pkg_count\", \"class\":\"$class\", \"tooltip\":\"$pkg_list\"}"
