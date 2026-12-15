#!/bin/sh
# Applies jfox prefs + userChrome.css to an existing stock Firefox profile.
# Usage: install-profile.sh <profile-dir>   (find it in about:profiles)
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
profile=$1
[ -d "$profile" ] || { echo "no such dir: $profile" >&2; exit 1; }

[ -f "$profile/user.js" ] && cp "$profile/user.js" "$profile/user.js.bak"
sed -n 's/^pref(/user_pref(/p' "$root/settings/prefs.js" > "$profile/user.js"

mkdir -p "$profile/chrome"
cp "$root/settings/userChrome.css" "$profile/chrome/userChrome.css"
