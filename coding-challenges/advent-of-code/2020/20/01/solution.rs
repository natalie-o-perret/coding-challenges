#[path = "../jigsaw.rs"]
mod jigsaw;

fn corner_product(source: &str) -> String {
    jigsaw::solve(source, 1)
}

fn main() {
    jigsaw::check();
    let source = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", corner_product(&source));
}
