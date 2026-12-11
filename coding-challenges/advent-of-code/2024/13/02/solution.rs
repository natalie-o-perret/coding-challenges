#[path = "../01/solution.rs"]
#[allow(dead_code)]
mod first;
fn main() {
    assert_eq!(first::cost([2, 2, 1, 1, 4, 4], None), 4);
    assert_eq!(
        first::solve(
            "Button A: X+1, Y+0\nButton B: X+0, Y+1\nPrize: X=2, Y=3",
            true
        ),
        40000000000009
    );
    println!(
        "Rust: {}",
        first::solve(&std::fs::read_to_string("../input.txt").unwrap(), true)
    );
}
