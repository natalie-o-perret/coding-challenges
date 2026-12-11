#[derive(Clone)]
pub struct Group {
    team: usize,
    units: i128,
    hp: i128,
    attack: i128,
    kind: String,
    initiative: i128,
    weak: Vec<String>,
    immune: Vec<String>,
}
// shortcut: group values fit 1..10^6 and at most 10^4 groups, widen the bounds for larger armies.
pub fn parse(source: &str) -> Vec<Group> {
    let mut groups = Vec::new();
    let mut team = None;
    for line in source.lines().map(str::trim).filter(|l| !l.is_empty()) {
        if line == "Immune System:" {
            team = Some(0);
            continue;
        }
        if line == "Infection:" {
            team = Some(1);
            continue;
        }
        let (units, rest) = line.split_once(" units each with ").expect("Invalid group");
        let (hp, rest) = rest.split_once(" hit points").unwrap();
        let (traits, rest) = if let Some(rest) = rest.strip_prefix(" (") {
            let (t, r) = rest.split_once(")").unwrap();
            (t, r)
        } else {
            ("", rest)
        };
        let rest = rest.strip_prefix(" with an attack that does ").unwrap();
        let (attack, rest) = rest.split_once(' ').unwrap();
        let (kind, initiative) = rest.split_once(" damage at initiative ").unwrap();
        assert!(!kind.is_empty() && kind.bytes().all(|c| c.is_ascii_lowercase()));
        let mut g = Group {
            team: team.expect("Missing army"),
            units: units.parse().unwrap(),
            hp: hp.parse().unwrap(),
            attack: attack.parse().unwrap(),
            kind: kind.into(),
            initiative: initiative.parse().unwrap(),
            weak: vec![],
            immune: vec![],
        };
        assert!(
            [g.units, g.hp, g.attack, g.initiative]
                .iter()
                .all(|n| *n > 0 && *n <= 1_000_000),
            "Group values must be in 1..1000000"
        );
        for trait_ in traits.split("; ").filter(|s| !s.is_empty()) {
            let (target, text) = if let Some(s) = trait_.strip_prefix("weak to ") {
                (&mut g.weak, s)
            } else {
                (
                    &mut g.immune,
                    trait_.strip_prefix("immune to ").expect("Invalid trait"),
                )
            };
            target.extend(text.split(", ").map(str::to_string));
        }
        assert!(!g.weak.iter().any(|k| g.immune.contains(k)));
        assert!(!groups.iter().any(|h: &Group| h.initiative == g.initiative));
        groups.push(g);
    }
    assert!(
        groups.len() <= 10000
            && groups.iter().any(|g| g.team == 0)
            && groups.iter().any(|g| g.team == 1)
    );
    groups
}
fn power(g: &Group, n: i128, boost: i128) -> i128 {
    n * (g.attack + if g.team == 0 { boost } else { 0 })
}
fn damage(a: &Group, b: &Group, n: i128, boost: i128) -> i128 {
    if b.immune.contains(&a.kind) {
        0
    } else {
        power(a, n, boost) * if b.weak.contains(&a.kind) { 2 } else { 1 }
    }
}
pub fn fight(groups: &[Group], boost: i128) -> (i32, i128) {
    let mut units: Vec<i128> = groups.iter().map(|g| g.units).collect();
    loop {
        let mut alive: Vec<usize> = (0..groups.len()).filter(|&i| units[i] > 0).collect();
        let team = groups[alive[0]].team;
        if alive.iter().all(|&i| groups[i].team == team) {
            return (team as i32, units.iter().sum());
        }
        alive.sort_by_key(|&i| {
            std::cmp::Reverse((power(&groups[i], units[i], boost), groups[i].initiative))
        });
        let mut chosen = vec![false; groups.len()];
        let mut targets = vec![None; groups.len()];
        for &i in &alive {
            let target = alive
                .iter()
                .copied()
                .filter(|&j| {
                    groups[i].team != groups[j].team
                        && !chosen[j]
                        && damage(&groups[i], &groups[j], units[i], boost) > 0
                })
                .max_by_key(|&j| {
                    (
                        damage(&groups[i], &groups[j], units[i], boost),
                        power(&groups[j], units[j], boost),
                        groups[j].initiative,
                    )
                });
            if let Some(j) = target {
                targets[i] = Some(j);
                chosen[j] = true;
            }
        }
        alive.sort_by_key(|&i| std::cmp::Reverse(groups[i].initiative));
        let mut killed = 0;
        for i in alive {
            if let Some(j) = targets[i] {
                let loss =
                    units[j].min(damage(&groups[i], &groups[j], units[i], boost) / groups[j].hp);
                units[j] -= loss;
                killed += loss;
            }
        }
        if killed == 0 {
            return (-1, units.iter().sum());
        }
    }
}
pub fn minimum_winning_boost(groups: &[Group]) -> i128 {
    // At this bound every possible power ordering is stable and immune hits kill whole groups.
    let bound = 1
        + (groups.iter().map(|g| g.units).max().unwrap()
            * groups.iter().map(|g| g.attack).max().unwrap())
        .max(
            groups
                .iter()
                .filter(|g| g.team == 1)
                .map(|g| g.units * g.hp)
                .max()
                .unwrap(),
        );
    for boost in 0..=bound {
        let (winner, n) = fight(groups, boost);
        if winner == 0 {
            return n;
        }
    }
    panic!("No winning boost")
}
pub fn check() {
    let nonmonotonic="Immune System:\n10 units each with 17 hit points (weak to cold) with an attack that does 5 cold damage at initiative 6\n7 units each with 30 hit points (weak to slashing) with an attack that does 13 fire damage at initiative 4\n2 units each with 52 hit points with an attack that does 11 slashing damage at initiative 2\nInfection:\n13 units each with 38 hit points with an attack that does 12 fire damage at initiative 5\n3 units each with 11 hit points with an attack that does 13 slashing damage at initiative 3\n9 units each with 37 hit points (weak to fire) with an attack that does 3 cold damage at initiative 1";
    let groups = parse(nonmonotonic);
    assert_eq!(fight(&groups, 0).1, 16);
    assert_eq!(fight(&groups, 11), (0, 5));
    assert_eq!(fight(&groups, 14).0, -1);
    assert_eq!(minimum_winning_boost(&groups), 5);
    let win="Immune System:\n1 units each with 10 hit points with an attack that does 10 fire damage at initiative 2\nInfection:\n1 units each with 10 hit points with an attack that does 1 cold damage at initiative 1";
    assert_eq!(fight(&parse(win), 0), (0, 1));
    assert_eq!(minimum_winning_boost(&parse(win)), 1);
    assert_eq!(fight(&parse(&win.replace("10 fire", "1 fire")), 0), (-1, 2));
}
