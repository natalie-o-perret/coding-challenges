use std::collections::{BTreeMap, VecDeque};

fn shortest_route(text: &str, return_home: bool) -> usize {
    let grid: Vec<&[u8]> = text
        .trim_end_matches(['\r', '\n'])
        .lines()
        .map(str::as_bytes)
        .collect();
    assert!(!grid.is_empty() && !grid[0].is_empty(), "empty maze");
    let (width, height) = (grid[0].len(), grid.len());
    let mut points = BTreeMap::new();
    for (y, row) in grid.iter().enumerate() {
        assert_eq!(row.len(), width, "expected rectangular maze");
        for (x, &cell) in row.iter().enumerate() {
            match cell {
                b'0'..=b'9' => assert!(
                    points.insert(cell, (x, y)).is_none(),
                    "duplicate numbered location"
                ),
                b'#' | b'.' => (),
                _ => panic!("invalid maze cell"),
            }
        }
    }
    assert!(points.contains_key(&b'0'), "missing start");
    let locations: Vec<_> = points.values().copied().collect();
    let n = locations.len();
    let mut distances = vec![vec![0usize; n]; n];
    for (start, &p) in locations.iter().enumerate() {
        let mut visited = vec![usize::MAX; width.checked_mul(height).unwrap()];
        visited[p.1 * width + p.0] = 0;
        let mut queue = VecDeque::from([p]);
        while let Some((x, y)) = queue.pop_front() {
            for (dx, dy) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                let (nx, ny) = (x as isize + dx, y as isize + dy);
                if nx < 0 || ny < 0 || nx >= width as isize || ny >= height as isize {
                    continue;
                }
                let (nx, ny) = (nx as usize, ny as usize);
                if grid[ny][nx] != b'#' && visited[ny * width + nx] == usize::MAX {
                    visited[ny * width + nx] = visited[y * width + x].checked_add(1).unwrap();
                    queue.push_back((nx, ny));
                }
            }
        }
        for (target, &(x, y)) in locations.iter().enumerate() {
            assert_ne!(
                visited[y * width + x],
                usize::MAX,
                "unreachable numbered location"
            );
            distances[start][target] = visited[y * width + x];
        }
    }
    let full = 1usize << n;
    let mut dp = vec![vec![usize::MAX; n]; full];
    dp[1][0] = 0;
    for mask in 1..full {
        for last in 0..n {
            if dp[mask][last] == usize::MAX {
                continue;
            }
            for target in 0..n {
                if mask & (1 << target) == 0 {
                    let next = mask | (1 << target);
                    dp[next][target] = dp[next][target]
                        .min(dp[mask][last].checked_add(distances[last][target]).unwrap());
                }
            }
        }
    }
    (0..n)
        .filter(|&last| dp[full - 1][last] != usize::MAX)
        .map(|last| {
            dp[full - 1][last]
                .checked_add(if return_home { distances[last][0] } else { 0 })
                .unwrap()
        })
        .min()
        .unwrap()
}

fn main() {
    let sample = "###########\n#0.1.....2#\n#.#######.#\n#4.......3#\n###########";
    assert_eq!(shortest_route(sample, false), 14);
    assert_eq!(shortest_route(sample, true), 20);
    assert_eq!(shortest_route("0.2", false), 2);
    assert_eq!(shortest_route("0", true), 0);
    println!(
        "Rust: {}",
        shortest_route(&std::fs::read_to_string("../input.txt").unwrap(), false)
    );
}
