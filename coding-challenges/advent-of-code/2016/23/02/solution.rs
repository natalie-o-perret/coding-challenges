#[path = "../../common/assembunny.rs"]
mod assembunny;
fn solve(text: &str) -> i64 {
    assembunny::run(text, 12, 0)
}
fn main() {
    assembunny::self_test();
    assert_eq!(solve("inc a"), 13);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
