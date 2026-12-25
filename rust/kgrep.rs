use std::env;
use std::fs::File;
use std::io::Read;
use std::process;

fn build_table(p: &[u8]) -> Vec<usize> {
    let mut table = vec![0; p.len()];
    let mut k = 0;
    for i in 1..p.len() {
        while k > 0 && p[i] != p[k] {
            k = table[k - 1];
        }
        if p[i] == p[k] {
            k += 1;
        }
        table[i] = k;
    }
    table
}

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() != 4 {
        eprintln!("usage: {} <buffer_size> <pattern> <file>", args[0]);
        process::exit(1);
    }
    let size: usize = args[1].parse().unwrap_or(0);
    let pattern = args[2].as_bytes();
    if size == 0 || pattern.is_empty() {
        eprintln!("invalid buffer size or pattern");
        process::exit(1);
    }
    let mut file = match File::open(&args[3]) {
        Ok(f) => f,
        Err(e) => {
            eprintln!("{}: {}", args[3], e);
            process::exit(1);
        }
    };

    let table = build_table(pattern);
    let mut buf = vec![0u8; size];
    let mut state = 0;
    let mut matches: u64 = 0;
    let mut read_calls: u64 = 0;

    loop {
        let n = match file.read(&mut buf) {
            Ok(n) => n,
            Err(e) => {
                eprintln!("read: {}", e);
                process::exit(1);
            }
        };
        if n == 0 {
            break;
        }
        read_calls += 1;
        for &c in &buf[..n] {
            while state > 0 && c != pattern[state] {
                state = table[state - 1];
            }
            if c == pattern[state] {
                state += 1;
            }
            if state == pattern.len() {
                matches += 1;
                state = table[state - 1];
            }
        }
    }

    println!("read calls : {}", read_calls);
    println!("matches    : {}", matches);
}
