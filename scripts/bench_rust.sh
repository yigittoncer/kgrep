#!/bin/sh
export LC_ALL=C
gcc -O2 src/kgrep.c -o kgrep
rustc -C opt-level=2 rust/kgrep.rs -o kgrep_rs || exit 1
status=""

compare() {
    if [ "$(./kgrep kmp $2 $3 $4)" = "$(./kgrep_rs $2 $3 $4)" ]; then r=OK; else r=FAIL; fi
    status="$status $1:$r"
    hyperfine -N --warmup 3 --runs 10 --output=pipe --export-csv results/rust_$1.csv "./kgrep kmp $2 $3 $4" "./kgrep_rs $2 $3 $4"
}

compare text 4096 dunya data/big.txt
compare random 4096 qzXkPmWvRt data/random.txt
compare dna 4096 ACGTACGTAC data/dna.txt
compare repeat 4096 AAAAAAAAAB data/aaa.txt
compare small_buffer 16 dunya data/big.txt

python3 -c 'import csv,glob
for f in sorted(glob.glob("results/rust_*.csv")):
    for r in csv.DictReader(open(f)):
        print(f[13:-4], "|", r["command"].split()[0], "|", round(float(r["mean"])*1000, 1), "ms")'
echo "$status"
