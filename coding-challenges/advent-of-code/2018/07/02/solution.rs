mod steps {
    include!("../01/solution.rs");
    pub fn answer(input: &str) -> u64 {
        checks();
        solve(input, 5, 60).unwrap().1
    }
}
fn main() {
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", steps::answer(&input));
}
