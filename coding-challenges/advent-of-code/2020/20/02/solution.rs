#[path = "../jigsaw.rs"]
mod jigsaw;

fn water_roughness(source: &str) -> String {
    jigsaw::solve(source, 2)
}

fn main() {
    jigsaw::check();
    let source = std::fs::read_to_string("../input.txt").expect("read input");
    println!("Rust: {}", water_roughness(&source));
}
