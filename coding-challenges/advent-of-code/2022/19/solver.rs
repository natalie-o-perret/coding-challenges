use std::collections::HashMap;
type State = (i32, [i32; 3], [i32; 4]);
fn search(
    time: i32,
    stock: [i32; 3],
    robots: [i32; 4],
    costs: &[[i32; 3]; 4],
    caps: &[i32; 3],
    memo: &mut HashMap<State, i32>,
) -> i32 {
    let key = (time, stock, robots);
    if let Some(&v) = memo.get(&key) {
        return v;
    }
    let mut result = robots[3] * time;
    for kind in (0..4).rev() {
        if kind < 3 && robots[kind] >= caps[kind] {
            continue;
        }
        let (mut wait, mut possible) = (0, true);
        for i in 0..3 {
            let missing = costs[kind][i] - stock[i];
            if missing > 0 {
                if robots[i] == 0 {
                    possible = false;
                    break;
                }
                wait = wait.max((missing + robots[i] - 1) / robots[i]);
            }
        }
        let left = time - wait - 1;
        if !possible || left <= 0 {
            continue;
        }
        let mut bots = robots;
        bots[kind] += 1;
        if robots[3] * (wait + 1) + bots[3] * left + left * (left - 1) / 2 <= result {
            continue;
        }
        let mut resources = [0; 3];
        for i in 0..3 {
            resources[i] = (stock[i] + robots[i] * (wait + 1) - costs[kind][i])
                .min((caps[i] * left - bots[i] * (left - 1)).max(0));
        }
        result =
            result.max(robots[3] * (wait + 1) + search(left, resources, bots, costs, caps, memo));
    }
    memo.insert(key, result);
    result
}
pub fn geodes(costs: [[i32; 3]; 4], minutes: i32) -> i32 {
    let mut caps = [0; 3];
    for i in 0..3 {
        caps[i] = costs.iter().map(|c| c[i]).max().unwrap();
    }
    search(
        minutes,
        [0; 3],
        [1, 0, 0, 0],
        &costs,
        &caps,
        &mut HashMap::new(),
    )
}
pub fn solve(s: &str, part: u8) -> String {
    let mut total = if part == 1 { 0 } else { 1 };
    for (index, l) in s.lines().enumerate() {
        if part == 2 && index == 3 {
            break;
        }
        let v: Vec<i32> = l
            .split(|c: char| !c.is_ascii_digit())
            .filter(|n| !n.is_empty())
            .map(|n| n.parse().unwrap())
            .collect();
        assert_eq!(v.len(), 7);
        let costs = [[v[1], 0, 0], [v[2], 0, 0], [v[3], v[4], 0], [v[5], 0, v[6]]];
        if part == 1 {
            total += v[0] * geodes(costs, 24);
        } else {
            total *= geodes(costs, 32);
        }
    }
    total.to_string()
}
