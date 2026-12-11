use std::collections::HashMap;
fn pattern(text: &str) -> Vec<String> {
    let rows: Vec<_> = text.split('/').map(str::to_string).collect();
    let n = rows.len();
    assert!(
        (2..=4).contains(&n)
            && rows
                .iter()
                .all(|r| r.len() == n && r.bytes().all(|c| c == b'.' || c == b'#'))
    );
    rows
}
fn enhance(rows: &[String], rules: &HashMap<Vec<String>, Vec<String>>) -> Vec<String> {
    let n = rows.len();
    let b = if n % 2 == 0 { 2 } else { 3 };
    let mut output = vec![String::new(); n / b * (b + 1)];
    for y in (0..n).step_by(b) {
        for x in (0..n).step_by(b) {
            let key: Vec<_> = rows[y..y + b]
                .iter()
                .map(|r| r[x..x + b].to_string())
                .collect();
            let replacement = rules.get(&key).expect("Missing rule");
            for dy in 0..=b {
                output[y / b * (b + 1) + dy].push_str(&replacement[dy]);
            }
        }
    }
    output
}
fn visit(
    rows: Vec<String>,
    remaining: usize,
    rules: &HashMap<Vec<String>, Vec<String>>,
    cache: &mut HashMap<(Vec<String>, usize), u64>,
) -> u64 {
    let key = (rows.clone(), remaining);
    if let Some(&answer) = cache.get(&key) {
        return answer;
    }
    let mut image = rows;
    for _ in 0..remaining.min(3) {
        image = enhance(&image, rules);
    }
    let answer = if remaining <= 3 {
        image
            .iter()
            .map(|r| r.bytes().filter(|c| *c == b'#').count() as u64)
            .sum()
    } else {
        let mut total = 0;
        for y in (0..9).step_by(3) {
            for x in (0..9).step_by(3) {
                total += visit(
                    image[y..y + 3]
                        .iter()
                        .map(|r| r[x..x + 3].to_string())
                        .collect(),
                    remaining - 3,
                    rules,
                    cache,
                );
            }
        }
        total
    };
    cache.insert(key, answer);
    answer
}
pub fn count_pixels(source: &str, iterations: usize) -> u64 {
    let mut rules = HashMap::new();
    for line in source.lines() {
        let (left, right) = line.trim().split_once(" => ").expect("Invalid rule");
        let mut rows = pattern(left);
        let output = pattern(right);
        let n = rows.len();
        assert!(n <= 3 && output.len() == n + 1);
        for _ in 0..4 {
            for variant in [
                rows.clone(),
                rows.iter().map(|r| r.chars().rev().collect()).collect(),
            ] {
                if let Some(previous) = rules.insert(variant, output.clone()) {
                    assert_eq!(previous, output, "Conflicting symmetric rules");
                }
            }
            rows = (0..n)
                .map(|y| {
                    (0..n)
                        .map(|x| rows[n - 1 - x].as_bytes()[y] as char)
                        .collect()
                })
                .collect();
        }
    }
    visit(
        vec![".#.".to_string(), "..#".to_string(), "###".to_string()],
        iterations,
        &rules,
        &mut HashMap::new(),
    )
}
