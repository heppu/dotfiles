#!/bin/sh

pkgs=$(flatpak remote-ls --updates --columns=application 2>/dev/null | sed '/^$/d')
pkg_count=$(printf '%s' "$pkgs" | sed '/^$/d' | wc -l)
pkg_list=$(printf '%s' "$pkgs" | sed ':a;N;$!ba;s/\n/\\r/g')

echo "{\"text\":\"$pkg_count\", \"tooltip\":\"$pkg_list\"}"
