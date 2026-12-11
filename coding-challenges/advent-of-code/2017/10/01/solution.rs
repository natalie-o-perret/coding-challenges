#[path = "../../common/knot.rs"]
mod knot;
fn solve(source: &str) -> usize {
    let lengths: Vec<usize> = source
        .trim_end_matches(['\r', '\n'])
        .split(',')
        .map(|s| s.parse().unwrap())
        .collect();
    assert!(lengths.iter().all(|&n| n <= 256));
    let ring = knot::sparse(&lengths, 256, 1);
    ring[0] * ring[1]
}
fn main() {
    assert_eq!(&knot::sparse(&[3, 4, 1, 5], 5, 1)[..2], &[3, 4]);
    assert_eq!(solve("1,2,3"), 0);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
