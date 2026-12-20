#!/usr/bin/env bash
set -euo pipefail

inner=$(dirname -- "${BASH_SOURCE[0]}")/support/observe-prime.sh
d=$(mktemp -d "${TMPDIR:-/tmp}/prime7560.XXXXXX")
trap 'rm -rf -- "$d"' EXIT
mkdir "$d/artifact" "$d/home" "$d/project" "$d/tmp" "$d/run"
cp -- "$inner" "$d/smoke.sh"
asset=prime-agent-0.10.0-linux-x64.tar.gz
curl -fsSL --max-time 45 "https://github.com/PrimeIntellect-ai/prime-agent/releases/download/v0.10.0/$asset" -o "$d/$asset"
printf '%s  %s\n' c16bd2af5e77b53f49b914a44742c4cf6a67c5ed5000041430b78dbd4c3bcbec "$d/$asset" | sha256sum -c -
tar -xzf "$d/$asset" -C "$d/artifact"
timeout 32 bwrap --unshare-all --die-with-parent --clearenv \
    --setenv PATH /usr/bin:/bin --setenv HOME /work/home --setenv TMPDIR /work/tmp \
    --setenv XDG_CONFIG_HOME /work/home/.config --setenv XDG_DATA_HOME /work/home/.local/share \
    --setenv XDG_CACHE_HOME /work/home/.cache \
    --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib64 /lib64 \
    --dev /dev --proc /proc --bind "$d" /work --chdir /work/project -- /usr/bin/bash /work/smoke.sh
