#!/bin/sh
export LC_ALL=C
mkdir -p results
gcc -O2 src/kgrep.c -o kgrep
H="hyperfine -N --warmup 3 --runs 10 --output=pipe"

$H -L algo naive,kmp,bm -L pat "bu,dunya,bu benim ilk projem" --export-csv results/length.csv './kgrep {algo} 4096 "{pat}" data/big.txt'

$H -L algo naive,kmp,bm --export-csv results/input_text.csv './kgrep {algo} 4096 "dunya, bu " data/big.txt'
$H -L algo naive,kmp,bm --export-csv results/input_random.csv './kgrep {algo} 4096 qzXkPmWvRt data/random.txt'
$H -L algo naive,kmp,bm --export-csv results/input_dna.csv './kgrep {algo} 4096 ACGTACGTAC data/dna.txt'
$H -L algo naive,kmp,bm --export-csv results/input_repeat.csv './kgrep {algo} 4096 AAAAAAAAAB data/aaa.txt'

$H -L mode 16,64,256,1024,4096,16384,65536,262144,1048576,mmap --export-csv results/buffer.csv './kgrep kmp {mode} dunya data/big.txt'

$H -L pat "dunya,bu benim ilk projem" --export-csv results/grep.csv './kgrep bm mmap "{pat}" data/big.txt' 'grep -F -c "{pat}" data/big.txt'
