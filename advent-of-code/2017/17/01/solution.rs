use std::fs;
fn spinlock(step: usize, count: usize) -> usize {
    let mut buffer = vec![0];
    let mut position = 0;
    for value in 1..=count {
        position = (position + step % buffer.len()) % buffer.len() + 1;
        buffer.insert(position, value);
    }
    buffer[(position + 1) % buffer.len()]
}
fn main() {
    assert_eq!(spinlock(3, 2017), 638);
    assert_eq!(spinlock(0, 3), 0);
    let step = fs::read_to_string("../input.txt")
        .unwrap()
        .trim()
        .parse()
        .unwrap();
    println!("Rust: {}", spinlock(step, 2017));
}
