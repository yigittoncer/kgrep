#!/bin/sh
export LC_ALL=C
OUT=results/summary.txt
: > $OUT
H="hyperfine -N --runs 10 --output=pipe --style none"
DROP="sh -c 'sync; echo 3 > /proc/sys/vm/drop_caches'"

save() {
    awk -F, -v s="$1" -v c="$2" 'NR==2 {printf "%s | %s | %.1f\n", s, c, $(NF-6)*1000}' results/last.csv >> $OUT
    echo "$1: $2"
}
bench() {
    $H --warmup 3 --export-csv results/last.csv "$2" > /dev/null
    save "$1" "$2"
}

for prog in ./kgrep ./kgrep_clang ./kgrep_rs; do
    for algo in naive kmp bm; do
        for pat in bu dunya "'bu benim ilk projem'"; do
            bench length "$prog $algo 4096 $pat data/big.txt"
        done
        bench input "$prog $algo 4096 'dunya, bu ' data/big.txt"
        bench input "$prog $algo 4096 qzXkPmWvRt data/random.txt"
        bench input "$prog $algo 4096 ACGTACGTAC data/dna.txt"
        bench input "$prog $algo 4096 AAAAAAAAAB data/aaa.txt"
        bench input "$prog $algo 4096 conditions data/natural.txt"
        bench mmap "$prog $algo mmap dunya data/big.txt"
    done
    for size in 16 64 256 1024 4096 16384 65536 262144 1048576 mmap; do
        bench buffer "$prog kmp $size dunya data/big.txt"
    done
done

for pat in dunya "'bu benim ilk projem'"; do
    bench grep "./kgrep auto mmap $pat data/big.txt"
    bench grep "grep -F -c $pat data/big.txt"
done
bench grep "./kgrep auto mmap conditions data/natural.txt"
bench grep "grep -F -c conditions data/natural.txt"

for cmd in "./kgrep kmp 4096 dunya data/big.txt" "./kgrep_rs kmp 4096 dunya data/big.txt" "grep -F -c dunya data/big.txt"; do
    $H --prepare "$DROP" --export-csv results/last.csv "$cmd" > /dev/null
    save cold "$cmd"
    bench warm "$cmd"
done

for prog in ./kgrep ./kgrep_rs; do
    for mode in 4096 mmap; do
        n=$(perf stat -x, -r 5 -e page-faults $prog kmp $mode dunya data/big.txt 2>&1 >/dev/null | awk -F, '/page-faults/ {print $1}')
        echo "faults | $prog kmp $mode | $n" >> $OUT
    done
done
for size in 16 64 256 1024 4096 16384 65536 262144 1048576 mmap; do
    n=$(./kgrep kmp $size dunya data/big.txt | awk '/read calls/ {print $4}')
    echo "reads | $size | $n" >> $OUT
done

rm results/last.csv
[ -n "$SUDO_USER" ] && chown -R $SUDO_USER results
clear
cat $OUT
