pub fn solve(source: &str, part: usize) -> i64 {
    let (mut depth, mut score, mut garbage) = (0, 0, 0);
    let (mut inside, mut cancel) = (false, false);
    for c in source.trim().chars() {
        if cancel {
            cancel = false;
        } else if inside {
            match c {
                '!' => cancel = true,
                '>' => inside = false,
                _ => garbage += 1,
            }
        } else {
            match c {
                '<' => inside = true,
                '{' => {
                    depth += 1;
                    score += depth;
                }
                '}' => {
                    depth -= 1;
                    assert!(depth >= 0);
                }
                ',' => (),
                _ => panic!("invalid stream"),
            }
        }
    }
    assert!(depth == 0 && !inside && !cancel);
    if part == 1 {
        score
    } else {
        garbage
    }
}
