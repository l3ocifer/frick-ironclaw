#!/bin/sh
# Fetch only the release and its matching startup files. Do not execute
# upstream code before all files pass the independent digest checks.
set -eu
test "$(dpkg --print-architecture)" = amd64
tag=ironclaw-v1.4.1
revision=b011eb3932a0e1ab8bbe833893599ca9ae4925c5
asset=ironclaw-x86_64-unknown-linux-musl.tar.gz
fetch() {
    curl --proto '=https' --proto-redir '=https' --retry 3 --max-time 180 -fsSL "$1" -o "$2"
}
fetch "https://github.com/nearai/ironclaw/releases/download/$tag/$asset" "$asset"
for file in entrypoint.sh config.toml config.production.toml config.hosted-single-tenant.toml config.hosted-single-tenant-volume.toml; do
    fetch "https://raw.githubusercontent.com/nearai/ironclaw/$revision/docker/reborn/$file" "$file"
done
sha256sum --strict -c release.sha256
mkdir -p /release/profiles
tar -xzf "$asset" -C /release --strip-components=1 ironclaw-x86_64-unknown-linux-musl/ironclaw
install -m 0755 entrypoint.sh /release/ironclaw-reborn-entrypoint
install -m 0644 ./*.toml /release/profiles/
