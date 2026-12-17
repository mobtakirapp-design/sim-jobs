#!/bin/bash
# Only the holder of the private key can open the results.
set -euo pipefail
cd "$RUNNER_TEMP"
mkdir -p out results
K=$(/usr/bin/openssl rand -hex 32)
echo "::add-mask::$K"
export K
tar cf - results | zstd -q -6 | /usr/bin/openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 -salt -pass env:K -out out/results.enc
printf '%s' "$K" | /usr/bin/openssl pkeyutl -encrypt -pubin -inkey "$GITHUB_WORKSPACE/results_public.pem" -pkeyopt rsa_padding_mode:oaep -out out/key.bin
