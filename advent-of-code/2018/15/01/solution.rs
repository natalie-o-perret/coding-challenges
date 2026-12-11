include!("../combat.rs");
fn main() {
    check();
    println!(
        "Rust: {}",
        solve(
            &std::fs::read_to_string("../input.txt").expect("Input"),
            false
        )
    );
}
