#!/bin/sh
gcc -O2 src/kgrep.c -o kgrep

check() {
    want=$(./kgrep naive mmap $1 $2 | grep matches)
    for algo in naive kmp bm; do
        for mode in 7 4096 mmap; do
            got=$(./kgrep $algo $mode $1 $2 | grep matches)
            if [ "$got" = "$want" ]; then echo "OK $algo $mode $2"; else echo "FAIL $algo $mode $2"; fi
        done
    done
}

check dunya data/big.txt
check ACGTACGTAC data/dna.txt
check AAAAAAAAAA data/aaa.txt
