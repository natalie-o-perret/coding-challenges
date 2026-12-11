#[path = "../../device.rs"]
mod device;
fn solve(source: &str) -> i64 {
    device::solve(source, 16, 2)
}
fn main() {
    device::self_test();
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
