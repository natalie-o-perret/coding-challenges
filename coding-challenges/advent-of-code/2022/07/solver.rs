use std::collections::HashMap;
pub fn solve(s: &str, part: u8) -> String {
    let mut path = Vec::<String>::new();
    let mut dirs = HashMap::<Vec<String>, i64>::from([(vec![], 0)]);
    let mut files = HashMap::<Vec<String>, i64>::new();
    for line in s.lines() {
        let w: Vec<_> = line.split_whitespace().collect();
        assert!(w.len() >= 2);
        if w[0] == "$" {
            if w[1] == "cd" {
                match w[2] {
                    "/" => path.clear(),
                    ".." => {
                        path.pop().expect("root parent");
                    }
                    name => path.push(name.to_string()),
                }
                dirs.entry(path.clone()).or_default();
            } else {
                assert_eq!(w[1], "ls");
            }
        } else {
            let mut p = path.clone();
            p.push(w[1].to_string());
            if w[0] == "dir" {
                dirs.entry(p).or_default();
            } else {
                let n = w[0].parse::<i64>().unwrap();
                assert!(n >= 0);
                files.insert(p, n);
            }
        }
    }
    for (path, size) in files {
        for i in 0..path.len() {
            *dirs.entry(path[..i].to_vec()).or_default() += size;
        }
    }
    if part == 1 {
        dirs.values()
            .filter(|&&n| n <= 100000)
            .sum::<i64>()
            .to_string()
    } else {
        let required = (dirs[&Vec::<String>::new()] - 40000000).max(0);
        dirs.values()
            .filter(|&&n| n >= required)
            .min()
            .unwrap()
            .to_string()
    }
}
