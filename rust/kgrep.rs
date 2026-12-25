use std::env;
use std::fs::File;
use std::io::Read;

fn naive(text: &[u8], word: &[u8]) -> u64 {
    let mut count = 0;
    let mut i = 0;
    while i + word.len() <= text.len() {
        let mut j = 0;
        while j < word.len() && text[i + j] == word[j] {
            j += 1;
        }
        if j == word.len() {
            count += 1;
        }
        i += 1;
    }
    count
}

fn make_table(word: &[u8]) -> Vec<usize> {
    let mut table = vec![0; word.len()];
    let mut j = 0;
    for i in 1..word.len() {
        while j > 0 && word[i] != word[j] {
            j = table[j - 1];
        }
        if word[i] == word[j] {
            j += 1;
        }
        table[i] = j;
    }
    table
}

fn kmp(text: &[u8], word: &[u8], table: &[usize]) -> u64 {
    let mut count = 0;
    let mut j = 0;
    for &c in text {
        while j > 0 && c != word[j] {
            j = table[j - 1];
        }
        if c == word[j] {
            j += 1;
        }
        if j == word.len() {
            count += 1;
            j = table[j - 1];
        }
    }
    count
}


fn make_shift(word: &[u8]) -> [usize; 256] {
    let m = word.len();
    let mut shift = [m; 256];
    for i in 0..m - 1 {
        shift[word[i] as usize] = m - 1 - i;
    }
    shift
}

fn bmh(text: &[u8], word: &[u8], shift: &[usize; 256]) -> u64 {
    let m = word.len();
    let mut count = 0;
    let mut i = 0;
    while i + m <= text.len() {
        let mut j = m;
        while j > 0 && text[i + j - 1] == word[j - 1] {
            j -= 1;
        }
        if j == 0 {
            count += 1;
        }
        i += shift[text[i + m - 1] as usize];
    }
    count
}

use std::os::fd::AsRawFd;

extern "C" {
    fn mmap(addr: *mut u8, len: usize, prot: i32, flags: i32, fd: i32, offset: i64) -> *mut u8;
}

fn search(algo: &str, text: &[u8], word: &[u8], table: &[usize], shift: &[usize; 256]) -> u64 {
    if algo == "naive" {
        naive(text, word)
    } else if algo == "kmp" {
        kmp(text, word, table)
    } else {
        bmh(text, word, shift)
    }
}

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() != 5 || args[3].is_empty() || (args[1] != "naive" && args[1] != "kmp" && args[1] != "bm") {
        println!("usage: kgrep_rs <naive|kmp|bm> <buffer_size|mmap> <pattern> <file>");
        return;
    }
    let algo = args[1].as_str();
    let word = args[3].as_bytes();
    let mut file = File::open(&args[4]).unwrap();

    let table = make_table(word);
    let shift = make_shift(word);
    let mut read_calls = 0;
    let mut matches = 0;

    if args[2] == "mmap" {
        let len = file.metadata().unwrap().len() as usize;
        let addr = unsafe { mmap(std::ptr::null_mut(), len, 1, 2, file.as_raw_fd(), 0) };
        assert!(addr as isize != -1, "mmap failed");
        let data = unsafe { std::slice::from_raw_parts(addr, len) };
        matches = search(algo, data, word, &table, &shift);
    } else {
        let size: usize = args[2].parse().unwrap();
        let mut buf = vec![0; size + word.len()];
        let mut keep = 0;

        loop {
            let n = file.read(&mut buf[keep..keep + size]).unwrap();
            if n == 0 {
                break;
            }
            read_calls += 1;
            let len = keep + n;
            matches += search(algo, &buf[..len], word, &table, &shift);
            keep = len.min(word.len() - 1);
            buf.copy_within(len - keep..len, 0);
        }
    }

    println!("read calls : {}", read_calls);
    println!("matches    : {}", matches);
}
