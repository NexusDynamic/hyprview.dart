#!/bin/sh
# What pulling a CI image costs on this machine, step by step: the job log
# shows nothing while the runner pulls an image, so this measures the parts
# of a pull separately (run by the manual `diagnose:runner` CI job).
#   tool/diagnose_runner.sh ghcr.io/gmeligio/flutter-android:3.50.1
#
# 1. network: downloads the image's largest layer from the registry
# 2. CPU:     decompresses it (docker does this while extracting)
# 3. disk:    writes and syncs 2 GiB where container files live
# Needs curl and jq; only ghcr.io images (anonymous pull tokens).
set -eu

image="${1:?usage: $0 ghcr.io/<repo>:<tag>}"
case "$image" in
  ghcr.io/*) ;;
  *) echo "only ghcr.io images are supported: $image" >&2; exit 2 ;;
esac
ref="${image#ghcr.io/}"
repo="${ref%:*}"
tag="${ref##*:}"
work="${TMPDIR:-/tmp}/diagnose_runner.$$"
mkdir -p "$work"
trap 'rm -rf "$work"' EXIT

now() { if [ -r /proc/uptime ]; then cut -d' ' -f1 /proc/uptime; else date +%s; fi; }
mbps() { awk -v b="$1" -v s="$2" 'BEGIN { printf "%.1f MB/s", (s > 0 ? b / s / 1e6 : 0) }'; }
gb() { awk -v b="$1" 'BEGIN { printf "%.2f GB", b / 1e9 }'; }
secs() { awk -v a="$1" -v b="$2" 'BEGIN { printf "%.1f", b - a }'; }
section() { printf '\n== %s ==\n' "$1"; }

section "machine"
uname -srm
echo "CPUs: $(nproc 2>/dev/null || echo ?)"
free -m 2>/dev/null || true
df -h "${TMPDIR:-/tmp}" 2>/dev/null || true

section "registry: $image"
accept='application/vnd.oci.image.index.v1+json,application/vnd.docker.distribution.manifest.list.v2+json,application/vnd.oci.image.manifest.v1+json,application/vnd.docker.distribution.manifest.v2+json'
t0=$(now)
token=$(curl -fsS "https://ghcr.io/token?scope=repository:$repo:pull" | jq -r .token)
manifest() {
  curl -fsS -H "Authorization: Bearer $token" -H "Accept: $accept" \
    "https://ghcr.io/v2/$repo/manifests/$1"
}
m=$(manifest "$tag")
if echo "$m" | jq -e '.manifests' >/dev/null; then
  m=$(manifest "$(echo "$m" | jq -r '.manifests[]
    | select(.platform.os == "linux" and .platform.architecture == "amd64")
    | .digest')")
fi
echo "token + manifest: $(secs "$t0" "$(now)") s"
total=$(echo "$m" | jq '[.layers[].size] | add')
layers=$(echo "$m" | jq '.layers | length')
digest=$(echo "$m" | jq -r '.layers | max_by(.size) | .digest')
size=$(echo "$m" | jq '.layers | max_by(.size) | .size')
echo "image: $(gb "$total") compressed in $layers layers; largest $(gb "$size")"

section "1. network: download the largest layer"
status=0
curl -fsSL -H "Authorization: Bearer $token" -o "$work/layer" \
  --max-time "${DIAGNOSE_MAX_TIME:-1200}" \
  -w 'connect %{time_connect} s, first byte %{time_starttransfer} s\n%{size_download} bytes in %{time_total} s from %{url_effective}\n' \
  "https://ghcr.io/v2/$repo/blobs/$digest" > "$work/curl.txt" || status=$?
# Drop the signed query string, but keep its expiry (se=): ghcr's storage
# URLs are short-lived, and a slow download can outlast one.
sed -e 's/?\(.*&\)*\(se=[^&]*\).*/ (\2)/' -e 's/%3A/:/g' "$work/curl.txt"
got=$(awk '/bytes in/ { print $1 }' "$work/curl.txt")
net_s=$(awk '/bytes in/ { print $4 }' "$work/curl.txt")
echo "=> $(mbps "$got" "$net_s"), $(gb "$got") of $(gb "$size")"
if [ "$status" -ne 0 ]; then
  echo "download failed (curl exit $status) after $net_s s"
  exit 1
fi

section "2. CPU: decompress it (single-threaded gzip, as docker does)"
t0=$(now)
unpacked=$(gunzip -c "$work/layer" | wc -c)
cpu_s=$(secs "$t0" "$(now)")
echo "$(gb "$unpacked") uncompressed in $cpu_s s => $(mbps "$unpacked" "$cpu_s") out"
rm -f "$work/layer"

section "3. disk: write and sync 2 GiB"
t0=$(now)
dd if=/dev/zero of="$work/disk" bs=1M count=2048 conv=fsync 2>&1 | tail -n 1
disk_s=$(secs "$t0" "$(now)")
echo "=> $(mbps 2147483648 "$disk_s")"
rm -f "$work/disk"

section "estimate for the whole image (layers are fetched in parallel)"
awk -v total="$total" -v size="$size" -v unpacked="$unpacked" \
    -v net="$net_s" -v cpu="$cpu_s" -v disk="$disk_s" 'BEGIN {
  ratio = unpacked / size
  dl = total / (size / net)
  dc = total / (size / cpu)
  wr = total * ratio / (2147483648 / disk)
  printf "download   ~%4.0f s\n", dl
  printf "decompress ~%4.0f s\n", dc
  printf "disk write ~%4.0f s (%.1f GB unpacked)\n", wr, total * ratio / 1e9
}'
