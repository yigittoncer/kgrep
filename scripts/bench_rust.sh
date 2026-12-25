#!/bin/sh
export LC_ALL=C

run() {
    hyperfine -N --warmup 3 --runs 10 --output=pipe --export-csv results/$1.csv "./kgrep $2" "./kgrep_rs $2"
}

run rust_text "kmp 4096 dunya data/big.txt"
run rust_random "kmp 4096 qzXkPmWvRt data/random.txt"
run rust_dna "kmp 4096 ACGTACGTAC data/dna.txt"
run rust_repeat "kmp 4096 AAAAAAAAAB data/aaa.txt"
run rust_small_buffer "kmp 16 dunya data/big.txt"
run rust_naive "naive 4096 dunya data/big.txt"
run rust_bm "bm 4096 dunya data/big.txt"
run rust_mmap "kmp mmap dunya data/big.txt"

clear
for f in results/rust_*.csv; do awk -F, 'NR>1 {printf "%-45s %7.1f ms\n", $1, $2*1000}' $f; done
