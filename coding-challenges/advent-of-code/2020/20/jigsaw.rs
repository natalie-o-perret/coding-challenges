use std::collections::{HashMap, HashSet};

#[derive(Clone)]
struct Variant {
    tile: usize,
    id: u64,
    grid: Vec<Vec<u8>>,
    top: Vec<u8>,
    bottom: Vec<u8>,
    left: Vec<u8>,
    right: Vec<u8>,
}

fn rotate(grid: &[Vec<u8>]) -> Vec<Vec<u8>> {
    (0..grid[0].len())
        .map(|x| (0..grid.len()).rev().map(|y| grid[y][x]).collect())
        .collect()
}

fn orientations(grid: &[Vec<u8>]) -> Vec<Vec<Vec<u8>>> {
    let flipped: Vec<Vec<u8>> = grid
        .iter()
        .map(|row| row.iter().copied().rev().collect())
        .collect();
    let mut result = Vec::new();
    for mut image in [grid.to_vec(), flipped] {
        for _ in 0..4 {
            result.push(image.clone());
            image = rotate(&image);
        }
    }
    result
}

fn search(
    all: &[Variant],
    by_top: &HashMap<Vec<u8>, Vec<usize>>,
    by_left: &HashMap<Vec<u8>, Vec<usize>>,
    width: usize,
    used: &mut [bool],
    placed: &mut Vec<usize>,
) -> bool {
    let position = placed.len();
    if position == used.len() {
        return true;
    }
    let candidates: Vec<usize> = if position % width != 0 {
        by_left
            .get(&all[placed[position - 1]].right)
            .cloned()
            .unwrap_or_default()
    } else if position >= width {
        by_top
            .get(&all[placed[position - width]].bottom)
            .cloned()
            .unwrap_or_default()
    } else {
        (0..all.len()).collect()
    };
    for index in candidates {
        let v = &all[index];
        if used[v.tile] || (position >= width && v.top != all[placed[position - width]].bottom) {
            continue;
        }
        used[v.tile] = true;
        placed.push(index);
        if search(all, by_top, by_left, width, used, placed) {
            return true;
        }
        placed.pop();
        used[v.tile] = false;
    }
    false
}

fn arrange(source: &str) -> (Vec<Variant>, usize) {
    let normalized = source.replace("\r\n", "\n");
    let blocks: Vec<&str> = normalized.trim().split("\n\n").collect();
    let mut all = Vec::new();
    let mut ids = HashSet::new();
    let mut by_top: HashMap<Vec<u8>, Vec<usize>> = HashMap::new();
    let mut by_left: HashMap<Vec<u8>, Vec<usize>> = HashMap::new();
    let mut size = 0;
    for (tile, block) in blocks.iter().enumerate() {
        let mut lines = block.lines();
        let header = lines.next().expect("missing tile header");
        let label = header
            .strip_prefix("Tile ")
            .and_then(|s| s.strip_suffix(':'))
            .expect("invalid tile header");
        assert!(
            !label.is_empty() && label.bytes().all(|c| c.is_ascii_digit()),
            "invalid tile id"
        );
        let id: u64 = label.parse().expect("tile id exceeds u64");
        assert!(id > 0 && ids.insert(id), "invalid or duplicate tile id");
        let grid: Vec<Vec<u8>> = lines.map(|s| s.as_bytes().to_vec()).collect();
        assert!(
            grid.len() >= 3 && (size == 0 || size == grid.len()),
            "tile dimensions differ or smaller than 3"
        );
        size = grid.len();
        assert!(
            grid.iter()
                .all(|row| row.len() == size && row.iter().all(|c| *c == b'.' || *c == b'#')),
            "invalid tile grid"
        );
        for image in orientations(&grid) {
            let v = Variant {
                tile,
                id,
                top: image[0].clone(),
                bottom: image[size - 1].clone(),
                left: image.iter().map(|r| r[0]).collect(),
                right: image.iter().map(|r| r[size - 1]).collect(),
                grid: image,
            };
            let index = all.len();
            by_top.entry(v.top.clone()).or_default().push(index);
            by_left.entry(v.left.clone()).or_default().push(index);
            all.push(v);
        }
    }
    let mut width = 1;
    while width * width < blocks.len() {
        width += 1;
    }
    assert_eq!(width * width, blocks.len(), "expected square tile count");
    let mut placed = Vec::new();
    assert!(
        search(
            &all,
            &by_top,
            &by_left,
            width,
            &mut vec![false; blocks.len()],
            &mut placed
        ),
        "no complete tile arrangement"
    );
    (placed.iter().map(|i| all[*i].clone()).collect(), width)
}

const MONSTER: [&[u8]; 3] = [
    b"                  # ",
    b"#    ##    ##    ###",
    b" #  #  #  #  #  #   ",
];

fn monster_cells(image: &[Vec<u8>]) -> HashSet<(usize, usize)> {
    let mut covered = HashSet::new();
    if image.len() < 3 || image[0].len() < 20 {
        return covered;
    }
    for y in 0..=image.len() - 3 {
        for x in 0..=image[0].len() - 20 {
            let cells: Vec<(usize, usize)> = MONSTER
                .iter()
                .enumerate()
                .flat_map(|(dy, row)| {
                    row.iter().enumerate().filter_map(move |(dx, c)| {
                        if *c == b'#' {
                            Some((y + dy, x + dx))
                        } else {
                            None
                        }
                    })
                })
                .collect();
            if cells.iter().all(|(r, c)| image[*r][*c] == b'#') {
                covered.extend(cells);
            }
        }
    }
    covered
}

fn roughness(image: &[Vec<u8>]) -> usize {
    let total = image.iter().flatten().filter(|c| **c == b'#').count();
    total
        - orientations(image)
            .iter()
            .map(|g| monster_cells(g).len())
            .max()
            .unwrap()
}

pub fn solve(source: &str, part: u8) -> String {
    let (placed, width) = arrange(source);
    if part == 1 {
        return [0, width - 1, placed.len() - width, placed.len() - 1]
            .iter()
            .try_fold(1u128, |p, i| p.checked_mul(placed[*i].id as u128))
            .expect("corner product exceeds u128")
            .to_string();
    }
    assert_eq!(part, 2);
    let size = placed[0].grid.len();
    let mut image = Vec::new();
    for row in 0..width {
        for y in 1..size - 1 {
            image.push(
                (0..width)
                    .flat_map(|column| {
                        placed[row * width + column].grid[y][1..size - 1]
                            .iter()
                            .copied()
                    })
                    .collect(),
            );
        }
    }
    roughness(&image).to_string()
}

pub fn check() {
    let tiny = (1..=4)
        .map(|id| format!("Tile {id}:\n...\n.#.\n..."))
        .collect::<Vec<_>>()
        .join("\n\n");
    assert_eq!(solve(&tiny, 1), "24");
    assert_eq!(solve(&tiny, 2), "4");
    let mut image = vec![vec![b'.'; 21]; 3];
    for offset in 0..2 {
        for (y, row) in MONSTER.iter().enumerate() {
            for (x, c) in row.iter().enumerate() {
                if *c == b'#' {
                    image[y][x + offset] = b'#';
                }
            }
        }
    }
    assert!(monster_cells(&image).len() > 15);
    assert_eq!(roughness(&image), 0);
    let grid = vec![b"#..".to_vec(), b".##".to_vec()];
    assert_eq!(rotate(&rotate(&rotate(&rotate(&grid)))), grid);
}
