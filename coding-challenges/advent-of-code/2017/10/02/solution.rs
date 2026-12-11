#[path = "../../common/knot.rs"]
mod knot;
fn solve(source: &str) -> String {
    knot::hash(source.trim_end_matches(['\r', '\n']))
        .iter()
        .map(|b| format!("{b:02x}"))
        .collect()
}
fn main() {
    assert_eq!(solve(""), "a2582a3a0e66e6e86e3812dcb672a272");
    assert_eq!(solve("1,2,3\n"), "3efbe78a8d82f29979031a4aa0b16a9d");
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
