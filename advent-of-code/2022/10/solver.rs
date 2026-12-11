pub fn solve(s: &str, part: u8) -> String {
    let (mut x, mut cycle, mut signal) = (1i64, 0i64, 0i64);
    let mut pixels = String::new();
    for l in s.lines() {
        let w: Vec<_> = l.split_whitespace().collect();
        let (duration, delta) = match w.as_slice() {
            ["noop"] => (1, 0),
            ["addx", n] => (2, n.parse::<i64>().unwrap()),
            _ => panic!("instruction"),
        };
        for _ in 0..duration {
            if cycle > 0 && cycle % 40 == 0 {
                pixels.push('\n');
            }
            pixels.push(if (cycle % 40 - x).abs() <= 1 {
                '#'
            } else {
                '.'
            });
            cycle += 1;
            if cycle <= 220 && (cycle - 20) % 40 == 0 {
                signal += cycle * x;
            }
        }
        x += delta;
    }
    if part == 1 {
        signal.to_string()
    } else {
        pixels
    }
}
