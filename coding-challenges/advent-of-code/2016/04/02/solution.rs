fn solve(s: &str, part: u8) -> String {
    let (mut total, mut found) = (0u64, None);
    for l in s.trim().lines() {
        let (body, checksum) = l.strip_suffix(']').unwrap().split_once('[').unwrap();
        assert!(checksum.len() == 5 && checksum.bytes().all(|c| c.is_ascii_lowercase()));
        let (name, id) = body.rsplit_once('-').unwrap();
        let id: u64 = id.parse().unwrap();
        assert!(name.bytes().all(|c| c == b'-' || c.is_ascii_lowercase()));
        let mut counts = [0usize; 26];
        for c in name.bytes() {
            if c != b'-' {
                counts[(c - b'a') as usize] += 1;
            }
        }
        let mut letters: Vec<usize> = (0..26).filter(|i| counts[*i] > 0).collect();
        letters.sort_by_key(|i| (std::cmp::Reverse(counts[*i]), *i));
        let expected: String = letters
            .iter()
            .take(5)
            .map(|i| (b'a' + *i as u8) as char)
            .collect();
        if expected != checksum {
            continue;
        }
        total += id;
        let decoded: String = name
            .bytes()
            .map(|c| {
                if c == b'-' {
                    ' '
                } else {
                    (b'a' + ((u64::from(c - b'a') + id % 26) % 26) as u8) as char
                }
            })
            .collect();
        if decoded == "northpole object storage" {
            found = Some(id);
        }
    }
    (if part == 1 {
        total
    } else {
        found.expect("northpole room missing")
    })
    .to_string()
}
fn main() {
    assert_eq!(solve("aaaaa-bbb-z-y-x-123[abxyz]\na-b-c-d-e-f-g-h-987[abcde]\nnot-a-real-room-404[oarel]\ntotally-real-room-200[decoy]\nmnqsgonkd-naidbs-rsnqzfd-1[ndsqa]",2),["1515","1"][2 as usize-1]);
    let input = std::fs::read_to_string("../input.txt").unwrap();
    println!("Rust: {}", solve(&input, 2));
}
