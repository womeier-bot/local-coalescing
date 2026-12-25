#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dune build --root . src/main_timed.exe
unset OCAMLRUNPARAM CAMLRUNPARAM
# The parser needs more than the default 8 MiB stack on color.
ulimit -s unlimited
out=$(mktemp _build/optimizer.XXXXXX)
trap 'rm -f "$out"' EXIT

for c in color sha_fast ack_3_9 binom demo1 demo2 even_10000 list_sum \
         sm_gauss_N sm_gauss_PrimInt sm_gauss_nat vs_easy vs_hard
do
  f=CertiRocq.Benchmarks.wasm.tests.$c.wasm
  echo "$c"
  time _build/default/src/main_timed.exe "evaluation/before/$f" "$out"
  cmp "$out" "evaluation/after/$f"
done
