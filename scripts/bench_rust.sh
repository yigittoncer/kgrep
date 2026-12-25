#!/bin/sh
export LC_ALL=C
gcc -O2 src/kgrep.c -o kgrep
rustc -C opt-level=2 rust/kgrep.rs -o kgrep_rs
H="hyperfine -N --warmup 3 --runs 10 --output=pipe"

$H --export-csv results/rust_text.csv './kgrep kmp 4096 dunya data/big.txt' './kgrep_rs 4096 dunya data/big.txt'
$H --export-csv results/rust_random.csv './kgrep kmp 4096 qzXkPmWvRt data/random.txt' './kgrep_rs 4096 qzXkPmWvRt data/random.txt'
$H --export-csv results/rust_dna.csv './kgrep kmp 4096 ACGTACGTAC data/dna.txt' './kgrep_rs 4096 ACGTACGTAC data/dna.txt'
$H --export-csv results/rust_repeat.csv './kgrep kmp 4096 AAAAAAAAAB data/aaa.txt' './kgrep_rs 4096 AAAAAAAAAB data/aaa.txt'
$H --export-csv results/rust_small_buffer.csv './kgrep kmp 16 dunya data/big.txt' './kgrep_rs 16 dunya data/big.txt'
