#!/usr/bin/env sh
set -e
MIRROR=https://downloads.alluxio.io/downloads/files
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

# https://downloads.alluxio.io/downloads/files/2.7.3/alluxio-2.7.3-bin.tar.gz

dl()
{
    ver=$1
    file="alluxio-${ver}-bin.tar.gz"
    url="${MIRROR}/${ver}/${file}"
    lfile="${DIR}/${file}"
    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "ERROR: failed to download $url" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    rm -f "$lfile"
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: bad sha256 for $url: '$sum'" >&2
        exit 1
    fi
    printf "  # %s\n" "$url"
    printf "  '%s': sha256:%s\n" "$ver" "$sum"
}

for v in "${@:-2.9.5}"; do
    dl "$v"
done
