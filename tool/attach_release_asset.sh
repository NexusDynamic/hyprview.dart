#!/bin/sh
# Attach a locally built file (e.g. a macOS or Windows zip) to an existing
# GitLab release, alongside the assets CI builds.
#
#   GITLAB_TOKEN=glpat-... tool/attach_release_asset.sh v0.3.0 hyprview-0.3.0-macos.zip ["macOS (zip)"]
#
# GITLAB_TOKEN is a personal access token with the "api" scope.
set -eu

if [ $# -lt 2 ] || [ -z "${GITLAB_TOKEN:-}" ]; then
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
fi

tag=$1
file=$2
name=${3:-$(basename "$file")}
version=${tag#v}
api=${GITLAB_API:-https://gitlab.au.dk/api/v4}
project=${GITLAB_PROJECT:-tech_ear-eeg%2Fhyperscanner-tools%2Fhyprview.dart}
url="$api/projects/$project/packages/generic/hyprview/$version/$(basename "$file")"

curl --fail --silent --show-error --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  --upload-file "$file" "$url" >/dev/null
curl --fail --silent --show-error --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  --data-urlencode "name=$name" --data-urlencode "url=$url" \
  --data "link_type=package" \
  "$api/projects/$project/releases/$tag/assets/links" >/dev/null
echo "Attached $name to $tag"
