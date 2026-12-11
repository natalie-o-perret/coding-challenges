mod tree {
    include!("../01/solution.rs");
    pub fn answer(input: &str) -> u64 {
        checks();
        solve(input).unwrap().1
    }
}
fn main() {
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", tree::answer(&input));
}
