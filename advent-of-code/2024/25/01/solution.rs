fn solve(source: &str) -> usize {
    let normalized = source.replace('\r', "");
    let (mut locks, mut keys) = (vec![], vec![]);
    for block in normalized.trim().split("\n\n") {
        let rows: Vec<_> = block.lines().map(str::as_bytes).collect();
        assert!(
            rows.len() == 7
                && rows
                    .iter()
                    .all(|r| r.len() == 5 && r.iter().all(|&c| c == b'#' || c == b'.'))
        );
        let lock = rows[0] == b"#####" && rows[6] == b".....";
        let key = rows[0] == b"....." && rows[6] == b"#####";
        assert!(lock || key);
        let mut profile = [0; 5];
        for x in 0..5 {
            let mut gap = false;
            for y in 0..7 {
                if rows[if lock { y } else { 6 - y }][x] == b'.' {
                    gap = true;
                } else {
                    assert!(!gap, "non-contiguous column");
                    profile[x] += 1;
                }
            }
            profile[x] -= 1;
        }
        if lock {
            locks.push(profile);
        } else {
            keys.push(profile);
        }
    }
    locks
        .iter()
        .map(|l| {
            keys.iter()
                .filter(|k| (0..5).all(|i| l[i] + k[i] <= 5))
                .count()
        })
        .sum()
}

fn main() {
    assert_eq!(solve("#####\n.....\n.....\n.....\n.....\n.....\n.....\n\n.....\n.....\n.....\n.....\n.....\n.....\n#####"),1);
    assert_eq!(solve("#####\n#####\n#####\n#####\n#####\n#####\n.....\n\n.....\n.....\n.....\n.....\n.....\n#####\n#####"),0);
    println!(
        "Rust: {}",
        solve(&std::fs::read_to_string("../input.txt").unwrap())
    );
}
