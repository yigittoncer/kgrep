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

Same three algorithms with read() and mmap() (no auto mode).

    rustc -O rust/kgrep.rs -o kgrep_rs
    ./kgrep_rs kmp 4096 dunya data/big.txt
    ./kgrep_rs bm mmap dunya data/big.txt

## Tests

    sh scripts/test.sh

## Measurements

Needs both programs above and a clang build of the C code.

    clang -O2 src/kgrep.c -o kgrep_clang
    sudo sh scripts/bench_all.sh

The numbers in the report are in results/summary.txt and results/extra.txt.
The CSV files are from earlier runs.
