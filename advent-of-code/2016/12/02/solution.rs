#[path = "../../common/assembunny.rs"]
mod assembunny;
fn main() {
    assert_eq!(
        assembunny::solve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0),
        42
    );
    assert_eq!(assembunny::solve("cpy c a", 1), 1);
    println!(
        "Rust: {}",
        assembunny::solve(
            &std::fs::read_to_string("../input.txt").unwrap(),
            if std::env::current_dir().unwrap().ends_with("02") {
                1
            } else {
                0
            }
        )
    );
}
