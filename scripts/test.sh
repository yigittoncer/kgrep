#!/bin/sh
gcc -O2 src/kgrep.c -o kgrep
check() {
    want=$(python3 -c 'import re,sys; print(len(re.findall(b"(?=" + re.escape(sys.argv[1].encode()) + b")", open(sys.argv[2], "rb").read())))' "$1" "$2")
    for algo in naive kmp bm; do
        for mode in 7 4096 mmap; do
            got=$(./kgrep $algo $mode "$1" "$2" | awk '/matches/ {print $3}')
            if [ "$got" = "$want" ]; then r=OK; else r=FAIL; fi
            echo "$r $algo $mode $1 $2 got=$got want=$want"
        done
    done
}
check dunya data/big.txt
check ACGTACGTAC data/dna.txt
check AAAAAAAAAA data/aaa.txt
check ab data/random.txt
