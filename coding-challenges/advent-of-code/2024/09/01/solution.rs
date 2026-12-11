use std::fs;
pub fn solve(source: &str, whole: bool) -> u64 {
    let text = source.trim();
    assert!(!text.is_empty() && text.bytes().all(|c| c.is_ascii_digit()));
    let sizes: Vec<usize> = text.bytes().map(|c| (c - b'0') as usize).collect();
    let mut disk = Vec::new();
    for (i, &size) in sizes.iter().enumerate() {
        disk.extend(std::iter::repeat_n(
            if i % 2 == 0 { (i / 2) as i64 } else { -1 },
            size,
        ));
    }
    if whole {
        for id in (0..sizes.len().div_ceil(2)).rev() {
            let size = sizes[2 * id];
            if size == 0 {
                continue;
            }
            let start = disk.iter().position(|&x| x == id as i64).unwrap();
            let mut p = 0;
            while p < start {
                if disk[p] != -1 {
                    p += 1;
                    continue;
                }
                let mut end = p;
                while end < start && disk[end] == -1 {
                    end += 1;
                }
                if end - p >= size {
                    for j in 0..size {
                        disk[p + j] = id as i64;
                        disk[start + j] = -1;
                    }
                    break;
                }
                p = end;
            }
        }
    } else if !disk.is_empty() {
        let (mut l, mut r) = (0, disk.len() - 1);
        while l < r {
            if disk[l] >= 0 {
                l += 1;
            } else if disk[r] < 0 {
                r -= 1;
            } else {
                disk[l] = disk[r];
                disk[r] = -1;
            }
        }
    }
    disk.iter()
        .enumerate()
        .filter(|(_, x)| **x >= 0)
        .map(|(i, x)| i as u64 * *x as u64)
        .sum()
}
fn main() {
    assert_eq!(solve("2333133121414131402", false), 1928);
    assert_eq!(solve("2333133121414131402", true), 2858);
    assert_eq!(solve("12023", true), 12);
    assert_eq!(solve("0", false), 0);
    println!(
        "Rust: {}",
        solve(&fs::read_to_string("../input.txt").unwrap(), false)
    );
}
