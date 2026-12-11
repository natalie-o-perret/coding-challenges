#[path = "../intcode.rs"]
mod intcode;
pub fn solve(text: &str, part: u8) -> i64 {
    let outputs = intcode::execute(&intcode::parse(text), &[if part == 1 { 1 } else { 5 }]);
    let answer = *outputs.last().expect("no diagnostic output");
    assert!(
        part != 1 || outputs[..outputs.len() - 1].iter().all(|&x| x == 0),
        "failed diagnostic"
    );
    answer
}
pub fn check() -> bool {
    solve("3,0,4,0,99", 1) == 1
        && solve("3,0,4,0,99", 2) == 5
        && intcode::execute(&[3, 9, 8, 9, 10, 9, 4, 9, 99, -1, 8], &[8]) == vec![1]
}
