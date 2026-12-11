#[path = "../common.rs"]
mod common;
fn main() {
    assert_eq!(
        common::solve(
            "byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678",
            1
        ),
        1
    );
    println!(
        "Rust: {}",
        common::solve(&std::fs::read_to_string("../input.txt").unwrap(), 1)
    );
}
