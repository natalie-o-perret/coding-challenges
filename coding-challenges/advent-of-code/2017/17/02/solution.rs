use std::fs;
fn after_zero(step: usize, count: usize) -> usize {
    let (mut position, mut answer) = (0, 0);
    for value in 1..=count {
        position = (position + step % value) % value + 1;
        if position == 1 {
            answer = value;
        }
    }
    answer
}
fn main() {
    assert_eq!(after_zero(3, 9), 9);
    assert_eq!(after_zero(0, 9), 1);
    let step = fs::read_to_string("../input.txt")
        .unwrap()
        .trim()
        .parse()
        .unwrap();
    println!("Rust: {}", after_zero(step, 50_000_000));
}
