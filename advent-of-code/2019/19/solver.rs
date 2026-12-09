#[path = "../intcode.rs"]
mod intcode;
use std::convert::TryInto;
fn beam(program: &[i64], x: usize, y: usize) -> bool {
    let result = intcode::execute(program, &[x.try_into().unwrap(), y.try_into().unwrap()]);
    assert!(
        result == [0] || result == [1],
        "beam must return one boolean"
    );
    result == [1]
}
pub fn square(mut probe: impl FnMut(usize, usize) -> bool, size: usize) -> usize {
    assert!(size > 0);
    let (mut previous, mut older) = (Vec::<usize>::new(), Vec::<usize>::new());
    for diagonal in 0.. {
        let mut current = vec![0; diagonal + 1];
        for (x, value) in current.iter_mut().enumerate() {
            let y = diagonal - x;
            if probe(x, y) {
                *value = 1
                    + (if x > 0 { previous[x - 1] } else { 0 })
                        .min(if y > 0 { previous[x] } else { 0 })
                        .min(if x > 0 && y > 0 { older[x - 1] } else { 0 });
            }
            if *value >= size {
                return (x + 1 - size) * 10000 + y + 1 - size;
            }
        }
        older = previous;
        previous = current;
    }
    unreachable!()
}
pub fn answer(text: &str, part2: bool) -> usize {
    let p = intcode::parse(text);
    if part2 {
        square(|x, y| beam(&p, x, y), 100)
    } else {
        (0..50)
            .flat_map(|y| (0..50).map(move |x| (x, y)))
            .filter(|&(x, y)| beam(&p, x, y))
            .count()
    }
}
pub fn checks() {
    intcode::self_test();
    assert_eq!(square(|x, y| x >= y, 3), 20000);
    assert_eq!(
        square(|x, y| x >= 2 && y >= 1 && (x, y) != (3, 2), 2),
        20003
    );
    assert!(beam(
        &intcode::parse("3,100,3,101,7,100,101,102,1008,102,0,102,4,102,99"),
        4,
        3
    ));
}
