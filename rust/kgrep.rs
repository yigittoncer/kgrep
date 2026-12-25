use std::env;
use std::fs::File;
use std::io::Read;

fn main() {
    let args: Vec<String> = env::args().collect();
    let size: usize = args[1].parse().unwrap();
    let pattern = args[2].as_bytes();
    let mut file = File::open(&args[3]).unwrap();

    let mut table = vec![0; pattern.len()];
    let mut k = 0;
    for i in 1..pattern.len() {
        while k > 0 && pattern[i] != pattern[k] { k = table[k - 1]; }
        if pattern[i] == pattern[k] { k += 1; }
        table[i] = k;
    }

    let mut buf = vec![0u8; size];
    let mut state = 0;
    let mut matches = 0;
    let mut read_calls = 0;

    loop {
        let n = file.read(&mut buf).unwrap();
        if n == 0 { break; }
        read_calls += 1;
        for &c in &buf[..n] {
            while state > 0 && c != pattern[state] { state = table[state - 1]; }
            if c == pattern[state] { state += 1; }
            if state == pattern.len() { matches += 1; state = table[state - 1]; }
        }
    }

    println!("read calls : {}", read_calls);
    println!("matches    : {}", matches);
}
