// SPDX-License-Identifier: AGPL-3.0-only
// mulhi128.rs: runs the printed Rust text kernel/coq/mulhi128/printed/pc_s1_1.rs.txt. Reads lines of sixteen numbers,
// writes for each the eight results. check_printed.py builds it with the text's path in the variable PRINTED.
use std::io::Read;
include!(env!("PRINTED"));

fn main() {
    let mut text = String::new();
    std::io::stdin().read_to_string(&mut text).expect("no input");
    let numbers: Vec<u32> = text.split_whitespace().map(|w| w.parse().expect("not a 32-bit number")).collect();
    let mut out = String::new();
    for row in numbers.chunks_exact(16) {
        let results = pc_s1_1(row.try_into().expect("sixteen numbers"));
        let words: Vec<String> = results.iter().map(|r| r.to_string()).collect();
        out.push_str(&words.join(" "));
        out.push('\n');
    }
    print!("{}", out);
}
