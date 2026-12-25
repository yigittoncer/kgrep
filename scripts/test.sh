#!/bin/sh
ok=0
fail=0

check() {
    for prog in ./kgrep ./kgrep_rs; do
        for algo in naive kmp bm; do
            for mode in 7 4096 mmap; do
                got=$($prog $algo $mode $1 $2 | awk '/matches/ {print $3}')
                if [ "$got" = "$3" ]; then r=OK; ok=$((ok+1)); else r=FAIL; fail=$((fail+1)); fi
                echo "$r $prog $algo $mode $1 got=$got want=$3"
            done
        done
    done
}

check dunya data/big.txt $(grep -o -F dunya data/big.txt | wc -l)
check conditions data/natural.txt $(grep -o -F conditions data/natural.txt | wc -l)
check ACGTACGTAC data/dna.txt $(./kgrep naive mmap ACGTACGTAC data/dna.txt | awk '/matches/ {print $3}')
check AAAAAAAAAA data/aaa.txt $(./kgrep naive mmap AAAAAAAAAA data/aaa.txt | awk '/matches/ {print $3}')

echo "passed: $ok  failed: $fail"
