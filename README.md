# kgrep

A small grep-like tool in C, written for the CS350 Operating Systems course at Ozyegin University. It counts the matches of a pattern in a file.

Search algorithms: naive, KMP, Boyer-Moore-Horspool.
File access: read() with a chosen buffer size, or mmap().

## Build

    gcc -O2 src/kgrep.c -o kgrep

## Test files

    sh scripts/make_data.sh

## Usage

    ./kgrep <naive|kmp|bm|auto> <buffer_size|mmap> <pattern> <file>
    ./kgrep kmp 4096 dunya data/big.txt
    ./kgrep bm mmap dunya data/big.txt

## Rust version

KMP with read(), for comparison with the C code.

    rustc -C opt-level=2 rust/kgrep.rs -o kgrep_rs
    ./kgrep_rs 4096 dunya data/big.txt

All measurements: sudo sh scripts/bench_all.sh (output: results/summary.txt)
