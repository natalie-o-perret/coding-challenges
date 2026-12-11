#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(
        solver::count_pixels(
            "../.# => ##./#../...\n.#./..#/### => #..#/..../..../#..#",
            2
        ),
        12
    );
    println!(
        "Rust: {}",
        solver::count_pixels(&std::fs::read_to_string("../input.txt").unwrap(), 18)
    );
}
