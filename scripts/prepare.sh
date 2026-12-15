#!/bin/sh
# Turns an extracted Firefox source tree into a jfox tree.
# Usage: prepare.sh <firefox-src-dir>
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$1"

grep -v '^#' "$root/patches/series" | while read -r p; do
  [ -z "$p" ] && continue
  echo "applying $p"
  patch -p1 -N < "$root/patches/$p"
done

rm -rf browser/branding/jfox
cp -R browser/branding/unofficial browser/branding/jfox
sed -i '' 's/Nightly/jfox/; s/=nightlyunofficial/=jfox/' \
  browser/branding/jfox/configure.sh \
  browser/branding/jfox/locales/en-US/brand.properties \
  browser/branding/jfox/locales/en-US/brand.ftl

cat "$root/settings/prefs.js" >> browser/app/profile/firefox.js

cp "$root/settings/policies.json" browser/app/distribution/
echo 'FINAL_TARGET_FILES.distribution += ["policies.json"]' >> browser/app/distribution/moz.build

cp "$root/mozconfig" mozconfig
