use std::collections::{HashMap, HashSet};

#[derive(Clone)]
pub struct Gate {
    pub a: String,
    pub op: String,
    pub b: String,
    pub out: String,
}

pub fn parse(source: &str) -> (HashMap<String, u8>, Vec<Gate>) {
    let normalized = source.replace('\r', "");
    let (initial, wiring) = normalized
        .trim()
        .split_once("\n\n")
        .expect("inputs and gates");
    let mut values = HashMap::new();
    for line in initial.lines() {
        let (name, bit) = line.split_once(": ").expect("input bit");
        assert!(bit == "0" || bit == "1");
        assert!(values
            .insert(name.to_string(), bit.parse().unwrap())
            .is_none());
    }
    let mut names: HashSet<String> = values.keys().cloned().collect();
    let gates: Vec<_> = wiring
        .lines()
        .map(|line| {
            let f: Vec<_> = line.split_whitespace().collect();
            assert_eq!(f.len(), 5);
            assert_eq!(f[3], "->");
            assert!(matches!(f[1], "AND" | "OR" | "XOR"));
            assert!(names.insert(f[4].to_string()));
            Gate {
                a: f[0].into(),
                op: f[1].into(),
                b: f[2].into(),
                out: f[4].into(),
            }
        })
        .collect();
    assert!(gates
        .iter()
        .all(|g| names.contains(&g.a) && names.contains(&g.b)));
    (values, gates)
}

pub fn evaluate(initial: &HashMap<String, u8>, gates: &[Gate]) -> u128 {
    let mut values = initial.clone();
    let mut pending: Vec<_> = gates.iter().collect();
    while !pending.is_empty() {
        let before = pending.len();
        pending.retain(|g| {
            if let (Some(&a), Some(&b)) = (values.get(&g.a), values.get(&g.b)) {
                let bit = match g.op.as_str() {
                    "AND" => a & b,
                    "OR" => a | b,
                    "XOR" => a ^ b,
                    _ => panic!("operator"),
                };
                values.insert(g.out.clone(), bit);
                false
            } else {
                true
            }
        });
        assert!(pending.len() < before, "cyclic circuit");
    }
    let mut bits = HashSet::new();
    let mut answer = 0u128;
    for (name, value) in values.iter().filter(|(k, _)| k.starts_with('z')) {
        let bit: u32 = name[1..].parse().expect("output bit");
        assert!(bit < 128 && bits.insert(bit), "output must fit u128");
        answer |= (*value as u128) << bit;
    }
    assert!((0..bits.len() as u32).all(|i| bits.contains(&i)));
    answer
}

fn key(op: &str, a: &str, b: &str) -> (String, String, String) {
    if a <= b {
        (op.into(), a.into(), b.into())
    } else {
        (op.into(), b.into(), a.into())
    }
}

type Pairs = Vec<(String, String)>;
type Alternative = (&'static str, usize, usize, bool);

struct Repairer<'a> {
    gates: &'a [Gate],
    index: HashMap<(String, String, String), usize>,
    basic: Vec<(usize, usize)>,
    width: usize,
    count: usize,
    seen: HashSet<(Vec<String>, Vec<String>)>,
}

impl Repairer<'_> {
    fn wire(&self, prefix: &str, bit: usize) -> String {
        format!("{prefix}{bit:0width$}", width = self.width)
    }
    fn find(&self, op: &str, a: &str, b: &str) -> Option<usize> {
        self.index.get(&key(op, a, b)).copied()
    }

    fn apply(
        &mut self,
        outputs: &[String],
        used: &HashSet<String>,
        swaps: &Pairs,
        requirements: &[(usize, String)],
    ) -> Option<Pairs> {
        let mut trial = outputs.to_vec();
        let mut touched = used.clone();
        let mut pairs = swaps.clone();
        for (producer, target) in requirements {
            let current = trial[*producer].clone();
            if current == *target {
                continue;
            }
            if touched.contains(&current) || touched.contains(target) {
                return None;
            }
            let other = trial.iter().position(|x| x == target)?;
            trial.swap(*producer, other);
            touched.insert(current.clone());
            touched.insert(target.clone());
            pairs.push((current, target.clone()));
            if pairs.len() > self.count {
                return None;
            }
        }
        if trial == outputs {
            None
        } else {
            self.search(&trial, &touched, &pairs)
        }
    }

    fn backtrack(
        &mut self,
        outputs: &[String],
        used: &HashSet<String>,
        swaps: &Pairs,
        alternatives: &[Alternative],
        requirements: &[(usize, String)],
    ) -> Option<Pairs> {
        if !requirements.is_empty() {
            if let Some(result) = self.apply(outputs, used, swaps, requirements) {
                return Some(result);
            }
        }
        for &(op, a, b, paired) in alternatives.iter().rev() {
            let candidates: Vec<_> = self
                .gates
                .iter()
                .filter(|g| {
                    g.op == op
                        && outputs.contains(&g.a)
                        && outputs.contains(&g.b)
                        && (!paired || self.find("AND", &g.a, &g.b).is_some())
                })
                .map(|g| (g.a.clone(), g.b.clone()))
                .collect();
            for (u, v) in candidates {
                for (u, v) in [(u.clone(), v.clone()), (v, u)] {
                    if let Some(result) = self.apply(outputs, used, swaps, &[(a, u), (b, v)]) {
                        return Some(result);
                    }
                }
            }
        }
        None
    }

    fn search(
        &mut self,
        outputs: &[String],
        used: &HashSet<String>,
        swaps: &Pairs,
    ) -> Option<Pairs> {
        let mut used_names: Vec<_> = used.iter().cloned().collect();
        used_names.sort();
        if !self.seen.insert((outputs.to_vec(), used_names)) {
            return None;
        }
        let (p0, mut carry) = self.basic[0];
        if outputs[p0] != self.wire("z", 0) {
            return self.apply(outputs, used, swaps, &[(p0, self.wire("z", 0))]);
        }
        let mut alternatives = vec![];
        for bit in 1..self.basic.len() {
            let (p, g) = self.basic[bit];
            alternatives.push(("XOR", p, carry, true));
            let s = self.find("XOR", &outputs[p], &outputs[carry]);
            let h = self.find("AND", &outputs[p], &outputs[carry]);
            let (Some(s), Some(h)) = (s, h) else {
                return self.backtrack(outputs, used, swaps, &alternatives, &[]);
            };
            if outputs[s] != self.wire("z", bit) {
                return self.backtrack(
                    outputs,
                    used,
                    swaps,
                    &alternatives,
                    &[(s, self.wire("z", bit))],
                );
            }
            alternatives.push(("OR", g, h, false));
            let Some(next) = self.find("OR", &outputs[g], &outputs[h]) else {
                return self.backtrack(outputs, used, swaps, &alternatives, &[]);
            };
            carry = next;
        }
        if outputs[carry] != self.wire("z", self.basic.len()) {
            return self.backtrack(
                outputs,
                used,
                swaps,
                &alternatives,
                &[(carry, self.wire("z", self.basic.len()))],
            );
        }
        // The entire ripple recurrence matches, proving the result for every input.
        if swaps.len() == self.count {
            Some(swaps.clone())
        } else {
            self.backtrack(outputs, used, swaps, &alternatives, &[])
        }
    }
}

pub fn repair(values: &HashMap<String, u8>, gates: &[Gate], pair_count: usize) -> String {
    let mut xs: Vec<_> = values
        .keys()
        .filter(|k| k.starts_with('x'))
        .cloned()
        .collect();
    xs.sort();
    let mut ys: Vec<_> = values
        .keys()
        .filter(|k| k.starts_with('y'))
        .cloned()
        .collect();
    ys.sort();
    assert!(!xs.is_empty() && xs.len() == ys.len());
    let mut r = Repairer {
        gates,
        index: HashMap::new(),
        basic: vec![],
        width: xs[0].len() - 1,
        count: pair_count,
        seen: HashSet::new(),
    };
    for (i, g) in gates.iter().enumerate() {
        assert!(r.index.insert(key(&g.op, &g.a, &g.b), i).is_none());
    }
    for i in 0..xs.len() {
        assert_eq!(xs[i], r.wire("x", i));
        assert_eq!(ys[i], r.wire("y", i));
        r.basic.push((
            r.find("XOR", &xs[i], &ys[i]).expect("input XOR"),
            r.find("AND", &xs[i], &ys[i]).expect("input AND"),
        ));
    }
    let outputs: Vec<_> = gates.iter().map(|g| g.out.clone()).collect();
    assert!((0..=xs.len()).all(|i| outputs.contains(&r.wire("z", i))));
    assert_eq!(
        outputs.iter().filter(|w| w.starts_with('z')).count(),
        xs.len() + 1
    );
    let solution = r
        .search(&outputs, &HashSet::new(), &vec![])
        .expect("no disjoint ripple-adder repair");
    let mut names: Vec<_> = solution.into_iter().flat_map(|(a, b)| [a, b]).collect();
    names.sort();
    names.join(",")
}

pub fn self_test() {
    let mut values = HashMap::new();
    for i in 0..4 {
        values.insert(format!("x{i:02}"), (5 >> i) & 1);
        values.insert(format!("y{i:02}"), (6 >> i) & 1);
    }
    let gate = |a: &str, op: &str, b: &str, out: &str| Gate {
        a: a.into(),
        op: op.into(),
        b: b.into(),
        out: out.into(),
    };
    let mut gates = vec![
        gate("x00", "XOR", "y00", "z00"),
        gate("x00", "AND", "y00", "c01"),
    ];
    for i in 1..4 {
        let (x, y, p, g, h, c) = (
            format!("x{i:02}"),
            format!("y{i:02}"),
            format!("p{i:02}"),
            format!("g{i:02}"),
            format!("h{i:02}"),
            format!("c{i:02}"),
        );
        gates.extend([
            gate(&x, "XOR", &y, &p),
            gate(&x, "AND", &y, &g),
            gate(&p, "XOR", &c, &format!("z{i:02}")),
            gate(&p, "AND", &c, &h),
            gate(
                &g,
                "OR",
                &h,
                &if i == 3 {
                    "z04".into()
                } else {
                    format!("c{:02}", i + 1)
                },
            ),
        ]);
    }
    assert_eq!(evaluate(&values, &gates), 11);
    assert_eq!(repair(&values, &gates, 0), "");
    let swaps: HashMap<_, _> = [
        ("z00", "z01"),
        ("z02", "z03"),
        ("p01", "g01"),
        ("p02", "g02"),
    ]
    .iter()
    .flat_map(|&(a, b)| [(a, b), (b, a)])
    .collect();
    let broken: Vec<_> = gates
        .iter()
        .cloned()
        .map(|mut g| {
            if let Some(out) = swaps.get(g.out.as_str()) {
                g.out = (*out).into();
            }
            g
        })
        .collect();
    assert_eq!(
        repair(&values, &broken, 4),
        "g01,g02,p01,p02,z00,z01,z02,z03"
    );
    for x in 0..16 {
        for y in 0..16 {
            for i in 0..4 {
                values.insert(format!("x{i:02}"), (x >> i) & 1);
                values.insert(format!("y{i:02}"), (y >> i) & 1);
            }
            assert_eq!(evaluate(&values, &gates), (x + y) as u128);
        }
    }
}
