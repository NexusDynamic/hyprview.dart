#!/bin/sh
# Build the macOS app with the `lsl` command line tool inside it and zip it
# for a release (then attach it with tool/attach_release_asset.sh).
#
#   tool/package_macos.sh 0.6.1      # -> dist/hyprview-0.6.1-macos.zip
#
# SKIP_BUILD=1 packages the existing release build. MACOS_SIGN_IDENTITY
# signs with a certificate instead of ad hoc ("-").
set -eu

if [ $# -lt 1 ]; then
  sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
fi

version=$1
identity=${MACOS_SIGN_IDENTITY:--}
ci=.gitlab-ci.yml
liblsl_tag=$(sed -n 's/^ *LIBLSL_TAG: *//p' $ci)
cli_version=$(sed -n 's/^ *LIBLSL_CLI_VERSION: *//p' $ci)
releases=$(sed -n 's/^ *LIBLSL_RELEASES: *//p' $ci)
app=build/macos/Build/Products/Release/hyprview.app
work=build/macos-package
zip=dist/hyprview-$version-macos.zip

if [ -z "${SKIP_BUILD:-}" ]; then
  flutter build macos --release --build-name "$version"
fi

rm -rf "$work"
mkdir -p "$work" dist
# The entitlements the app was signed with, to sign it again with them.
codesign -d --entitlements - --xml "$app" > "$work/entitlements.plist"
ditto "$app" "$work/hyprview.app"
app=$work/hyprview.app

# The tool (bin/lsl, lib/*.dylib) goes in Contents/Helpers: code anywhere
# but the bundle's code folders breaks its signature, and macOS then calls
# the app damaged. It keeps the bin/lib layout it finds its libraries by.
cli=lsl-cli-$cli_version-macos-arm64.zip
curl --fail --silent --show-error --location -o "$work/$cli" "$releases/$liblsl_tag/$cli"
helpers=$app/Contents/Helpers/lsl
mkdir -p "$helpers"
ditto -x -k "$work/$cli" "$helpers"
"$helpers/bin/lsl" --help >/dev/null

# Libraries before the tool, the tool before the app: a signature covers
# the signatures of the code inside it. The tool gets no entitlements, so it
# runs outside the app's sandbox from a terminal.
if [ "$identity" = "-" ]; then runtime=; else runtime="--options runtime --timestamp"; fi
for f in "$helpers"/lib/*.dylib "$helpers/bin/lsl"; do
  codesign --force --sign "$identity" $runtime "$f"
done
codesign --force --sign "$identity" $runtime \
  --entitlements "$work/entitlements.plist" "$app"
codesign --verify --deep --strict "$app"

rm -f "$zip"
ditto -c -k --keepParent "$app" "$zip"
echo "$zip (lsl tool: hyprview.app/Contents/Helpers/lsl/bin/lsl)"
