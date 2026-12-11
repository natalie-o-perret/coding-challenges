#[path = "../../common/vm.rs"]
mod vm;
fn main() {
    assert_eq!(vm::mul_count("set h 2\nmul h 3\nsub h -1"), 1);
    assert_eq!(vm::coprocessor("set h 2\nmul h 3\nsub h -1"), 7);
    println!(
        "Rust: {}",
        vm::coprocessor(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
