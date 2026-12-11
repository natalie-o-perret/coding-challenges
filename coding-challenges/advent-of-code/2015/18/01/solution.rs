use std::fs;

fn solve(source: &str, steps: usize, stuck: bool) -> Result<usize, &'static str> {
    let rows: Vec<&[u8]> = source
        .trim_end_matches(['\r', '\n'])
        .lines()
        .map(str::as_bytes)
        .collect();
    let height = rows.len();
    let width = rows.first().map_or(0, |row| row.len());
    if width == 0
        || rows
            .iter()
            .any(|row| row.len() != width || row.iter().any(|&c| c != b'#' && c != b'.'))
    {
        return Err("Invalid grid");
    }
    let corner = |x, y| (x == 0 || x == width - 1) && (y == 0 || y == height - 1);
    let mut lights: Vec<Vec<bool>> = rows
        .iter()
        .enumerate()
        .map(|(y, row)| {
            row.iter()
                .enumerate()
                .map(|(x, &c)| c == b'#' || (stuck && corner(x, y)))
                .collect()
        })
        .collect();
    for _ in 0..steps {
        let mut next = vec![vec![false; width]; height];
        for y in 0..height {
            for x in 0..width {
                let mut neighbours = 0;
                for dy in -1..=1 {
                    for dx in -1..=1 {
                        let nx = x as isize + dx;
                        let ny = y as isize + dy;
                        if (dx != 0 || dy != 0)
                            && nx >= 0
                            && nx < width as isize
                            && ny >= 0
                            && ny < height as isize
                            && lights[ny as usize][nx as usize]
                        {
                            neighbours += 1;
                        }
                    }
                }
                next[y][x] =
                    (stuck && corner(x, y)) || neighbours == 3 || (neighbours == 2 && lights[y][x]);
            }
        }
        lights = next;
    }
    Ok(lights.iter().flatten().filter(|&&on| on).count())
}

fn main() {
    let sample = ".#.#.#\n...##.\n#....#\n..#...\n#.#..#\n####..";
    assert_eq!(solve(sample, 4, false), Ok(4));
    assert_eq!(solve(sample, 5, true), Ok(17));
    assert_eq!(solve("...\n...\n...", 100, false), Ok(0));
    assert_eq!(solve("...\n...\n...", 100, true), Ok(4));
    assert_eq!(solve("...\n...\n...", 0, true), Ok(4));
    assert_eq!(solve("###\n...", 1, false), Ok(2));
    assert_eq!(solve("###", 1, false), Ok(1));
    assert_eq!(solve(".", 100, true), Ok(1));
    assert_eq!(solve("...", 100, true), Ok(2));
    assert_eq!(solve(".\n.\n.", 100, true), Ok(2));
    assert_eq!(solve("#", 1, false), Ok(0));
    for invalid in ["", "..\n.", ".x", " ."] {
        assert!(solve(invalid, 1, false).is_err());
    }
    println!(
        "Rust: {}",
        solve(
            &fs::read_to_string("../input.txt").expect("Cannot read input"),
            100,
            false
        )
        .expect("Invalid input")
    );
}
