use std::collections::{HashMap, HashSet};
type Reactions = HashMap<String, (u128, Vec<(String, u128)>)>;
fn chemical(term: &str) -> (String, u128) {
    let words: Vec<_> = term.split_whitespace().collect();
    assert_eq!(words.len(), 2);
    let n: u128 = words[0].parse().unwrap();
    assert!(n > 0);
    assert!(words[1].bytes().all(|c| c.is_ascii_uppercase()));
    (words[1].into(), n)
}
pub fn parse(text: &str) -> Reactions {
    let mut r = Reactions::new();
    for line in text.lines().filter(|l| !l.trim().is_empty()) {
        let (left, right) = line.trim().split_once(" => ").unwrap();
        let (name, amount) = chemical(right);
        assert_ne!(name, "ORE");
        assert!(r
            .insert(name, (amount, left.split(", ").map(chemical).collect()))
            .is_none());
    }
    fn visit(name: &str, r: &Reactions, active: &mut HashSet<String>, done: &mut HashSet<String>) {
        if name == "ORE" || done.contains(name) {
            return;
        }
        assert!(active.insert(name.into()), "Cyclic reaction");
        for (i, _) in &r.get(name).expect("Missing reaction").1 {
            visit(i, r, active, done);
        }
        active.remove(name);
        done.insert(name.into());
    }
    visit("FUEL", &r, &mut HashSet::new(), &mut HashSet::new());
    r
}
pub fn ore(r: &Reactions, fuel: u128) -> u128 {
    fn need(name: &str, amount: u128, r: &Reactions, surplus: &mut HashMap<String, u128>) -> u128 {
        if name == "ORE" {
            return amount;
        }
        let available = *surplus.get(name).unwrap_or(&0);
        let used = amount.min(available);
        let amount = amount - used;
        let (batch, inputs) = &r[name];
        let batches = amount / batch + u128::from(amount % batch != 0);
        surplus.insert(
            name.into(),
            available - used + batches.checked_mul(*batch).unwrap() - amount,
        );
        inputs
            .iter()
            .try_fold(0u128, |sum, (i, n)| {
                sum.checked_add(need(i, n.checked_mul(batches).unwrap(), r, surplus))
            })
            .unwrap()
    }
    need("FUEL", fuel, r, &mut HashMap::new())
}
pub fn maximum_fuel(r: &Reactions, budget: u128) -> u128 {
    let (mut low, mut high) = (0, 1u128);
    while ore(r, high) <= budget {
        high = high.checked_mul(2).unwrap();
    }
    while low + 1 < high {
        let mid = low + (high - low) / 2;
        if ore(r, mid) <= budget {
            low = mid;
        } else {
            high = mid;
        }
    }
    low
}
pub fn solve(text: &str, part: u8) -> String {
    let r = parse(text);
    (if part == 1 {
        ore(&r, 1)
    } else {
        maximum_fuel(&r, 1_000_000_000_000)
    })
    .to_string()
}
pub fn self_test() {
    let r=parse("10 ORE => 10 A\n1 ORE => 1 B\n7 A, 1 B => 1 C\n7 A, 1 C => 1 D\n7 A, 1 D => 1 E\n7 A, 1 E => 1 FUEL");
    let s = parse("3 ORE => 2 A\n3 A => 1 FUEL");
    assert_eq!(ore(&r, 1), 31);
    assert_eq!(ore(&r, 2), 62);
    assert_eq!(ore(&s, 2), 9);
    assert_eq!(maximum_fuel(&s, 9), 2);
    assert_eq!(maximum_fuel(&s, 0), 0);
}
