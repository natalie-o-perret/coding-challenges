#[path = "../01/solution.rs"]
#[allow(dead_code)]
mod first;
fn main() {
    assert_eq!(
        first::solve("p=0,0 v=1,0\np=15,0 v=-1,0", true, 101, 103),
        7
    );
    println!(
        "Rust: {}",
        first::solve(
            &std::fs::read_to_string("../input.txt").unwrap(),
            true,
            101,
            103
        )
    );
}
