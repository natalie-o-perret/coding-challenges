use std::collections::HashMap;

fn digits(s: &str, len: usize) -> bool {
    s.len() == len && s.bytes().all(|c| c.is_ascii_digit())
}
fn year(s: &str, lo: i32, hi: i32) -> bool {
    digits(s, 4) && s.parse::<i32>().is_ok_and(|n| n >= lo && n <= hi)
}
fn valid(p: &HashMap<&str, &str>) -> bool {
    let h = p["hgt"];
    let height = if let Some(n) = h.strip_suffix("cm") {
        n.parse::<u32>().is_ok_and(|v| (150..=193).contains(&v))
            && n.bytes().all(|c| c.is_ascii_digit())
    } else if let Some(n) = h.strip_suffix("in") {
        n.parse::<u32>().is_ok_and(|v| (59..=76).contains(&v))
            && n.bytes().all(|c| c.is_ascii_digit())
    } else {
        false
    };
    year(p["byr"], 1920, 2002)
        && year(p["iyr"], 2010, 2020)
        && year(p["eyr"], 2020, 2030)
        && height
        && p["hcl"].len() == 7
        && p["hcl"].starts_with('#')
        && p["hcl"].as_bytes()[1..]
            .iter()
            .all(|c| c.is_ascii_digit() || (b'a'..=b'f').contains(c))
        && ["amb", "blu", "brn", "gry", "grn", "hzl", "oth"].contains(&p["ecl"])
        && digits(p["pid"], 9)
}
pub fn solve(text: &str, part: usize) -> i64 {
    let normalized = text.replace("\r\n", "\n");
    let required = ["byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid"];
    let mut total = 0;
    let mut fields = HashMap::new();
    for line in normalized.lines().chain(std::iter::once("")) {
        if line.trim().is_empty() {
            if required.iter().all(|k| fields.contains_key(k)) && (part == 1 || valid(&fields)) {
                total += 1;
            }
            fields.clear();
        } else {
            for token in line.split_whitespace() {
                let (k, v) = token.split_once(':').expect("invalid field");
                assert!((required.contains(&k) || k == "cid") && !v.is_empty() && !v.contains(':'));
                assert!(fields.insert(k, v).is_none(), "duplicate field");
            }
        }
    }
    total
}
