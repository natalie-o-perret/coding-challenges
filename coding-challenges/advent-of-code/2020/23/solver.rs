fn cups(source: &str, total: usize, moves: usize) -> Vec<usize> {
    let text = source.trim();
    assert!(!text.is_empty() && text.bytes().all(|c| (b'1'..=b'9').contains(&c)));
    let labels: Vec<usize> = text.bytes().map(|c| (c - b'0') as usize).collect();
    let mut sorted = labels.clone();
    sorted.sort_unstable();
    assert!(
        labels.len() >= 4
            && sorted == (1..=labels.len()).collect::<Vec<_>>()
            && total >= labels.len()
    );
    let mut links = vec![0; total + 1];
    let mut previous = labels[0];
    for &label in labels.iter().skip(1) {
        links[previous] = label;
        previous = label;
    }
    for label in labels.len() + 1..=total {
        links[previous] = label;
        previous = label;
    }
    links[previous] = labels[0];
    let mut current = labels[0];
    for _ in 0..moves {
        let a = links[current];
        let b = links[a];
        let c = links[b];
        let mut destination = if current == 1 { total } else { current - 1 };
        while destination == a || destination == b || destination == c {
            destination = if destination == 1 {
                total
            } else {
                destination - 1
            };
        }
        links[current] = links[c];
        links[c] = links[destination];
        links[destination] = a;
        current = links[current];
    }
    links
}
pub fn solve(source: &str, part: u8) -> String {
    if part == 2 {
        let links = cups(source, 1_000_000, 10_000_000);
        ((links[1] as u64) * (links[links[1]] as u64)).to_string()
    } else {
        let links = cups(source, source.trim().len(), 100);
        let mut answer = String::new();
        let mut label = links[1];
        while label != 1 {
            answer.push_str(&label.to_string());
            label = links[label];
        }
        answer
    }
}
pub fn check() {
    let links = cups("389125467", 9, 10);
    assert_eq!(links[1], 9);
    assert_eq!(links[9], 2);
    assert_eq!(solve("389125467", 1), "67384529");
    assert_eq!(cups("1234", 4, 1)[1], 2);
}
