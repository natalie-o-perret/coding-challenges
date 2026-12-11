#[path = "../../common/assembunny.rs"]
mod assembunny;
fn solve(text: &str) -> i64 {
    assembunny::clock_seed(text)
}
fn main() {
    assembunny::self_test();
    assert_eq!(solve("dec a\nout a\ninc a\nout a\njnz 1 -4"), 1);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
