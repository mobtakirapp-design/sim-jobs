#!/bin/bash
# Downloads the encrypted build and job, checks their fingerprints, and opens them on the runner only.
set -euo pipefail
cd "$RUNNER_TEMP"
[[ "$JOB" =~ ^[a-z0-9-]{1,80}$ && "$BUILD" =~ ^[a-z0-9-]{1,80}$ ]]
mkdir -p build job results
gh release download "$BUILD" -R "$GITHUB_REPOSITORY" -p build.enc
gh release download jobs -R "$GITHUB_REPOSITORY" -p "$JOB.enc"
printf '%s  build.enc\n%s  %s.enc\n' "$BUILD_SHA" "$JOB_SHA" "$JOB" | shasum -a 256 -c - >/dev/null
# tar may stop before the last padding bytes. Read them to the end, or zstd fails with "Broken pipe".
untar() { local r=0; tar xf - -C "$1" 2>/dev/null || r=$?; cat >/dev/null; return $r; }
unseal() { /usr/bin/openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 -pass env:PASS -in "$1" | zstd -dc | untar "$2"; }
unseal build.enc build
unseal "$JOB.enc" job
rm -f build.enc "$JOB.enc"
