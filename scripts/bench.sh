#!/bin/sh
export LC_ALL=C
mkdir -p results
gcc -O2 src/kgrep.c -o kgrep

run() { hyperfine -N --warmup 3 --runs 10 --output=pipe "$@"; }

run -L algo naive,kmp,bm -L pat "bu,dunya,bu benim ilk projem" --export-csv results/length.csv './kgrep {algo} 4096 "{pat}" data/big.txt'

run -L algo naive,kmp,bm --export-csv results/input_text.csv './kgrep {algo} 4096 "dunya, bu " data/big.txt'
run -L algo naive,kmp,bm --export-csv results/input_random.csv './kgrep {algo} 4096 qzXkPmWvRt data/random.txt'
run -L algo naive,kmp,bm --export-csv results/input_dna.csv './kgrep {algo} 4096 ACGTACGTAC data/dna.txt'
run -L algo naive,kmp,bm --export-csv results/input_repeat.csv './kgrep {algo} 4096 AAAAAAAAAB data/aaa.txt'

run -L mode 16,64,256,1024,4096,16384,65536,262144,1048576,mmap --export-csv results/buffer.csv './kgrep kmp {mode} dunya data/big.txt'

run -L pat "dunya,bu benim ilk projem" --export-csv results/grep.csv './kgrep bm mmap "{pat}" data/big.txt' 'grep -F -c "{pat}" data/big.txt'

DROP="python3 -c 'import os; os.posix_fadvise(os.open(\"data/big.txt\", 0), 0, 0, os.POSIX_FADV_DONTNEED)'"
run -L mode 4096,mmap --prepare "$DROP" --export-csv results/cold.csv './kgrep kmp {mode} dunya data/big.txt'

python3 -c 'import csv,glob
for f in sorted(glob.glob("results/*.csv")):
    for r in csv.DictReader(open(f)):
        print(f[8:-4], "|", r["command"].replace("data/", ""), "|", round(float(r["mean"])*1000, 1), "ms")'
