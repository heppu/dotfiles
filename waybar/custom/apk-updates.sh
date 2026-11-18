#!/bin/sh

# --no-cache fetches fresh indexes without root, the system cache is only as new as the image.
pkgs=$(apk --no-cache list -u 2>/dev/null | awk '{print $1}')
pkg_count=$(echo $pkgs | wc -w)
pkg_list=$(echo $pkgs | sed 's/ /\\r/g')

class=; [ "$pkg_count" -gt 0 ] && class=update

echo "{\"text\":\"$pkg_count\", \"class\":\"$class\", \"tooltip\":\"$pkg_list\"}"
