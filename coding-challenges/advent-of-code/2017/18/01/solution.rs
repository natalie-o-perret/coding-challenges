#[path = "../../common/vm.rs"]
mod vm;
fn main() {
    assert_eq!(vm::recover("set a 1\nadd a 2\nmul a a\nmod a 5\nsnd a\nset a 0\nrcv a\njgz a -1\nset a 1\njgz a -2"),4);
    assert_eq!(
        vm::duet("snd 1\nsnd 2\nsnd p\nrcv a\nrcv b\nrcv c\nrcv d"),
        3
    );
    println!(
        "Rust: {}",
        vm::recover(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
