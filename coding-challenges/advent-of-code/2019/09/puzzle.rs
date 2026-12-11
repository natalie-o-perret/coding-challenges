#[path = "../intcode.rs"]
mod intcode;
pub fn solve(text: &str, part: u8) -> i64 {
    *intcode::execute(&intcode::parse(text), &[part as i64])
        .last()
        .expect("no BOOST output")
}
pub fn check() -> bool {
    let quine = [
        109, 1, 204, -1, 1001, 100, 1, 100, 1008, 100, 16, 101, 1006, 101, 0, 99,
    ];
    intcode::execute(&quine, &[]) == quine
        && intcode::execute(&[1102, 34915192, 34915192, 7, 4, 7, 99, 0], &[])
            == vec![1219070632396864]
        && solve("109,1,203,2,204,2,99", 2) == 2
}
