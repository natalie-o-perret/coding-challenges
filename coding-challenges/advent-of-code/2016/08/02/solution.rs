fn display(s: &str, w: usize, h: usize) -> Vec<Vec<bool>> {
    let mut p = vec![vec![false; w]; h];
    for l in s.trim().lines() {
        if let Some(r) = l.strip_prefix("rect ") {
            let (a, b) = r.split_once('x').unwrap();
            let (a, b): (usize, usize) = (a.parse().unwrap(), b.parse().unwrap());
            assert!(a <= w && b <= h);
            for row in p.iter_mut().take(b) {
                for v in row.iter_mut().take(a) {
                    *v = true;
                }
            }
        } else {
            let r = l.strip_prefix("rotate ").expect("invalid instruction");
            let (axis, args) = r.split_once('=').unwrap();
            let (a, b) = args.split_once(" by ").unwrap();
            let (a, b): (usize, usize) = (a.parse().unwrap(), b.parse().unwrap());
            let old = p.clone();
            match axis {
                "row y" => {
                    assert!(a < h);
                    for x in 0..w {
                        p[a][(x + b % w) % w] = old[a][x];
                    }
                }
                "column x" => {
                    assert!(a < w);
                    for y in 0..h {
                        p[(y + b % h) % h][a] = old[y][a];
                    }
                }
                _ => panic!("invalid axis"),
            }
        }
    }
    p
}

fn solve(s: &str, part: u8) -> String {
    let p = display(s, 50, 6);
    if part == 1 {
        p.iter().flatten().filter(|b| **b).count().to_string()
    } else {
        p.iter()
            .map(|r| {
                r.iter()
                    .map(|b| if *b { '#' } else { '.' })
                    .collect::<String>()
            })
            .collect::<Vec<_>>()
            .join("\n")
    }
}
fn main() {
    assert_eq!(solve("rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1",2),["6","....#.#...........................................\n#.#...............................................\n.#................................................\n.#................................................\n..................................................\n.................................................."][2 as usize-1]);
    assert_eq!(
        display(
            "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1",
            7,
            3
        ),
        [".#..#.#", "#.#....", ".#....."]
            .iter()
            .map(|r| r.bytes().map(|c| c == b'#').collect::<Vec<_>>())
            .collect::<Vec<_>>()
    );
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 2));
}
