#[path = "../solver.rs"]
mod solver;
fn main() {
    assert_eq!(
        solver::closest("p=<0,0,0>, v=<2,0,0>, a=<0,0,0>\np=<99999,0,0>, v=<1,0,0>, a=<0,0,0>"),
        1
    );
    assert_eq!(
        solver::survivors("p=<0,0,0>, v=<1,0,0>, a=<0,0,0>\np=<4000,0,0>, v=<-1,0,0>, a=<0,0,0>"),
        0
    );
    println!(
        "Rust: {}",
        solver::survivors(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
