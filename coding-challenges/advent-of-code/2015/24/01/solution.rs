use std::{cmp::Ordering, collections::HashMap, fmt, fs};

#[derive(Clone, Eq, PartialEq)]
struct Product(Vec<u32>);

impl Product {
    fn multiply(&self, weight: u64) -> Self {
        let mut digits = Vec::new();
        let mut carry = 0u128;
        for &digit in &self.0 {
            let value = u128::from(digit) * u128::from(weight) + carry;
            digits.push((value % 1_000_000_000) as u32);
            carry = value / 1_000_000_000;
        }
        while carry > 0 {
            digits.push((carry % 1_000_000_000) as u32);
            carry /= 1_000_000_000;
        }
        Self(digits)
    }
}

impl Ord for Product {
    fn cmp(&self, other: &Self) -> Ordering {
        self.0
            .len()
            .cmp(&other.0.len())
            .then_with(|| self.0.iter().rev().cmp(other.0.iter().rev()))
    }
}

impl PartialOrd for Product {
    fn partial_cmp(&self, other: &Self) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}

impl fmt::Display for Product {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let mut digits = self.0.iter().rev();
        write!(f, "{}", digits.next().unwrap())?;
        for digit in digits {
            write!(f, "{digit:09}")?;
        }
        Ok(())
    }
}

struct Search {
    weights: Vec<u64>,
    used: Vec<bool>,
    target: u64,
    memo: HashMap<Vec<bool>, bool>,
}

impl Search {
    fn partition(&mut self, left: usize) -> bool {
        if left == 1 {
            return true;
        }
        if let Some(&possible) = self.memo.get(&self.used) {
            return possible;
        }
        let state = self.used.clone();
        let first = self.used.iter().position(|&taken| !taken).unwrap();
        self.used[first] = true;
        let possible = self.weights[first] <= self.target
            && self.fill(first + 1, self.target - self.weights[first], left);
        self.used[first] = false;
        self.memo.insert(state, possible);
        possible
    }

    fn fill(&mut self, start: usize, need: u64, left: usize) -> bool {
        if need == 0 {
            return self.partition(left - 1);
        }
        let available: u64 = (start..self.weights.len())
            .filter(|&i| !self.used[i])
            .map(|i| self.weights[i])
            .sum();
        if available < need {
            return false;
        }
        let mut previous = 0;
        for i in start..self.weights.len() {
            let w = self.weights[i];
            if self.used[i] || w > need || w == previous {
                continue;
            }
            previous = w;
            self.used[i] = true;
            let possible = self.fill(i + 1, need - w, left);
            self.used[i] = false;
            if possible {
                return true;
            }
        }
        false
    }

    fn choose(
        &mut self,
        start: usize,
        count: usize,
        need: u64,
        product: &Product,
        groups: usize,
        best: &mut Option<Product>,
    ) {
        if count == 0 {
            if need == 0
                && self.partition(groups - 1)
                && best.as_ref().is_none_or(|value| product < value)
            {
                *best = Some(product.clone());
            }
            return;
        }
        let n = self.weights.len();
        if n - start < count || best.as_ref().is_some_and(|value| product >= value) {
            return;
        }
        if self.weights[start..start + count].iter().sum::<u64>() < need
            || self.weights[n - count..].iter().sum::<u64>() > need
        {
            return;
        }
        let mut previous = 0;
        for i in start..=n - count {
            let w = self.weights[i];
            if w > need || w == previous {
                continue;
            }
            previous = w;
            self.used[i] = true;
            self.choose(
                i + 1,
                count - 1,
                need - w,
                &product.multiply(w),
                groups,
                best,
            );
            self.used[i] = false;
        }
    }
}

fn solve(input: &[u64], groups: usize) -> Result<Product, &'static str> {
    if input.is_empty() || input.contains(&0) {
        return Err("Package weights must be positive");
    }
    let total = input
        .iter()
        .try_fold(0u64, |sum, &w| sum.checked_add(w))
        .ok_or("Total weight exceeds u64")?;
    if total % groups as u64 != 0 {
        return Err("Total weight must be divisible by the group count");
    }
    let mut weights = input.to_vec();
    weights.sort_unstable_by(|a, b| b.cmp(a));
    let mut search = Search {
        used: vec![false; weights.len()],
        weights,
        target: total / groups as u64,
        memo: HashMap::new(),
    };
    for size in 1..=input.len() {
        let mut best = None;
        search.choose(0, size, search.target, &Product(vec![1]), groups, &mut best);
        if let Some(value) = best {
            return Ok(value);
        }
    }
    Err("Packages cannot be partitioned into equal-weight groups")
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let sample = [1, 2, 3, 4, 5, 7, 8, 9, 10, 11];
    assert_eq!(solve(&sample, 3)?.to_string(), "99");
    assert_eq!(solve(&sample, 4)?.to_string(), "44");
    assert_eq!(solve(&[1, 2, 3, 4, 5, 9, 10, 12, 14], 3)?.to_string(), "90");
    assert_eq!(solve(&[1, 1, 1, 1, 2, 2, 2, 2], 3)?.to_string(), "4");
    assert_eq!(solve(&[1, 1, 1, 1, 2, 2, 2, 2], 4)?.to_string(), "2");
    assert_eq!(solve(&[1; 36], 3)?.to_string(), "1");
    assert_eq!(
        solve(&[1_000_000_000_000; 6], 3)?.to_string(),
        "1000000000000000000000000"
    );
    for invalid in [
        &[][..],
        &[0, 1, 2],
        &[1, 2, 4],
        &[1, 2, 3, 6],
        &[u64::MAX, 1],
    ] {
        assert!(solve(invalid, 3).is_err());
    }
    let input = fs::read_to_string("../input.txt")?
        .split_whitespace()
        .map(str::parse)
        .collect::<Result<Vec<u64>, _>>()?;
    println!("Rust: {}", solve(&input, 3)?);
    Ok(())
}
