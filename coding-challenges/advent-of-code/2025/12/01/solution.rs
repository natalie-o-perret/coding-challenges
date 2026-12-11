use std::collections::{BTreeSet, HashSet};

type Point = (i64, i64);

fn orientations(cells: &[Point]) -> BTreeSet<Vec<Point>> {
    let mut variants = BTreeSet::new();
    for flip in [1, -1] {
        let mut shape: Vec<_> = cells.iter().map(|&(x, y)| (x, y * flip)).collect();
        for _ in 0..4 {
            let left = shape.iter().map(|p| p.0).min().unwrap();
            let top = shape.iter().map(|p| p.1).min().unwrap();
            let mut normal: Vec<_> = shape.iter().map(|&(x, y)| (x - left, y - top)).collect();
            normal.sort_unstable();
            variants.insert(normal);
            shape = shape.iter().map(|&(x, y)| (-y, x)).collect();
        }
    }
    variants
}

fn pack(
    board: &mut [u64],
    counts: &mut [usize],
    slack: usize,
    remaining: usize,
    by_cell: &[Vec<usize>],
    placements: &[(usize, Vec<usize>)],
    failed: &mut HashSet<(Vec<u64>, Vec<usize>)>,
) -> bool {
    if remaining == 0 {
        return true;
    }
    let key = (board.to_vec(), counts.to_vec());
    if failed.contains(&key) {
        return false;
    }
    let Some(cell) = (0..by_cell.len()).find(|&c| board[c / 64] & (1 << (c % 64)) == 0) else {
        return false;
    };
    for &id in &by_cell[cell] {
        let (index, cells) = &placements[id];
        if counts[*index] == 0 || cells.iter().any(|&c| board[c / 64] & (1 << (c % 64)) != 0) {
            continue;
        }
        for &c in cells {
            board[c / 64] |= 1 << (c % 64);
        }
        counts[*index] -= 1;
        let answer = pack(
            board,
            counts,
            slack,
            remaining - 1,
            by_cell,
            placements,
            failed,
        );
        counts[*index] += 1;
        for &c in cells {
            board[c / 64] &= !(1 << (c % 64));
        }
        if answer {
            return true;
        }
    }
    if slack > 0 {
        board[cell / 64] |= 1 << (cell % 64);
        let answer = pack(
            board,
            counts,
            slack - 1,
            remaining,
            by_cell,
            placements,
            failed,
        );
        board[cell / 64] &= !(1 << (cell % 64));
        if answer {
            return true;
        }
    }
    failed.insert(key);
    false
}

fn fits(shapes: &[Vec<Point>], width: usize, height: usize, counts: &[usize]) -> bool {
    assert!(
        width > 0 && height > 0 && counts.len() == shapes.len(),
        "invalid region"
    );
    // Keep the search frontier on the shorter side.
    let (width, height) = (width.min(height), width.max(height));
    let size = width.checked_mul(height).expect("region is too large");
    let area = shapes
        .iter()
        .zip(counts)
        .try_fold(0usize, |a, (s, n)| a.checked_add(s.len().checked_mul(*n)?))
        .expect("area overflow");
    if area > size {
        return false;
    }
    let side = shapes
        .iter()
        .flatten()
        .map(|&(x, y)| x.max(y) as usize + 1)
        .max()
        .unwrap();
    let remaining = counts
        .iter()
        .try_fold(0usize, |a, n| a.checked_add(*n))
        .expect("count overflow");
    // Each present fits in a separate bounding square when enough slots exist.
    if remaining <= (width / side) * (height / side) {
        return true;
    }
    let mut by_cell = vec![vec![]; size];
    let mut placements = vec![];
    for (index, shape) in shapes.iter().enumerate() {
        if counts[index] == 0 {
            continue;
        }
        let mut unique = BTreeSet::new();
        for variant in orientations(shape) {
            let w = variant.iter().map(|p| p.0 as usize + 1).max().unwrap();
            let h = variant.iter().map(|p| p.1 as usize + 1).max().unwrap();
            if w > width || h > height {
                continue;
            }
            for y in 0..=height - h {
                for x in 0..=width - w {
                    let mut cells: Vec<_> = variant
                        .iter()
                        .map(|&(dx, dy)| (y + dy as usize) * width + x + dx as usize)
                        .collect();
                    cells.sort_unstable();
                    unique.insert(cells);
                }
            }
        }
        if unique.is_empty() {
            return false;
        }
        for cells in unique {
            for &cell in &cells {
                by_cell[cell].push(placements.len());
            }
            placements.push((index, cells));
        }
    }
    pack(
        &mut vec![0; size.div_ceil(64)],
        &mut counts.to_vec(),
        size - area,
        remaining,
        &by_cell,
        &placements,
        &mut HashSet::new(),
    )
}

fn solve(source: &str) -> usize {
    let source = source.replace('\r', "");
    let mut shapes = vec![];
    let mut regions = vec![];
    for block in source.trim().split("\n\n").filter(|s| !s.trim().is_empty()) {
        let lines: Vec<_> = block.lines().collect();
        if lines[0].ends_with(':') && !lines[0].contains('x') {
            let index: usize = lines[0]
                .trim_end_matches(':')
                .parse()
                .expect("invalid shape index");
            assert!(
                index == shapes.len() && lines.len() > 1,
                "invalid shape index"
            );
            let mut cells = vec![];
            for (y, row) in lines[1..].iter().enumerate() {
                assert!(row.len() == lines[1].len(), "ragged shape");
                for (x, c) in row.bytes().enumerate() {
                    assert!(c == b'#' || c == b'.', "invalid shape cell");
                    if c == b'#' {
                        cells.push((x as i64, y as i64));
                    }
                }
            }
            let left = cells.iter().map(|p| p.0).min().expect("empty shape");
            let top = cells.iter().map(|p| p.1).min().unwrap();
            shapes.push(
                cells
                    .into_iter()
                    .map(|(x, y)| (x - left, y - top))
                    .collect(),
            );
        } else {
            regions.extend(lines);
        }
    }
    assert!(!shapes.is_empty(), "missing shapes");
    regions
        .into_iter()
        .filter(|line| {
            let (dimensions, values) = line.split_once(':').expect("invalid region");
            let (w, h) = dimensions.split_once('x').expect("invalid dimensions");
            let counts: Vec<usize> = values
                .split_whitespace()
                .map(|s| s.parse().expect("invalid count"))
                .collect();
            fits(
                &shapes,
                w.parse().expect("invalid width"),
                h.parse().expect("invalid height"),
                &counts,
            )
        })
        .count()
}

fn main() {
    let cup = vec![(0, 0), (1, 0), (2, 0), (0, 1), (0, 2), (1, 2), (2, 2)];
    assert!(fits(&[cup.clone()], 4, 4, &[2]));
    assert!(!fits(&[cup], 3, 5, &[2]));
    assert!(fits(&[vec![(0, 0), (1, 0), (2, 0)]], 1, 3, &[1]));
    assert_eq!(orientations(&[(0, 0), (0, 1), (0, 2), (1, 2)]).len(), 8);
    assert_eq!(solve("0:\n##\n\n2x2: 2\n1x3: 2\n"), 1);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
