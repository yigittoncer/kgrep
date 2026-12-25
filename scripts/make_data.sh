#!/bin/sh
mkdir -p data
yes 'Bu bir test dosyasidir. Merhaba dunya, bu benim ilk projem!' | head -n 1000000 > data/big.txt
yes 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA' | head -n 1000000 > data/aaa.txt
base64 /dev/urandom | head -c 60000000 > data/random.txt
LC_ALL=C tr -dc 'ACGT' < /dev/urandom | head -c 60000000 > data/dna.txt
while cat /usr/share/common-licenses/*; do :; done 2>/dev/null | head -c 60000000 > data/natural.txt
