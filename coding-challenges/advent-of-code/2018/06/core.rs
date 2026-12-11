pub fn solve(source: &str, part: u8, threshold: i64) -> i64 {
    let ps: Vec<(i64, i64)> = source
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| {
            let (x, y) = l.split_once(',').expect("Invalid coordinate");
            let p = (
                x.trim().parse::<i64>().unwrap(),
                y.trim().parse::<i64>().unwrap(),
            );
            assert!(
                (-1_000_000_000..=1_000_000_000).contains(&p.0)
                    && (-1_000_000_000..=1_000_000_000).contains(&p.1)
            );
            p
        })
        .collect();
    assert!(!ps.is_empty());
    let mut distinct = ps.clone();
    distinct.sort();
    distinct.dedup();
    assert_eq!(distinct.len(), ps.len());
    let mut xs: Vec<i64> = ps.iter().map(|p| p.0).collect();
    xs.sort();
    let mut ys: Vec<i64> = ps.iter().map(|p| p.1).collect();
    ys.sort();
    let (xmin, xmax, ymin, ymax) = (xs[0], xs[xs.len() - 1], ys[0], ys[ys.len() - 1]);
    if part == 1 {
        let mut areas = vec![0i64; ps.len()];
        let mut infinite = vec![false; ps.len()];
        for y in ymin..=ymax {
            for x in xmin..=xmax {
                let mut best = i64::MAX;
                let mut owner = None;
                for (i, p) in ps.iter().enumerate() {
                    let d = (x - p.0).abs() + (y - p.1).abs();
                    if d < best {
                        best = d;
                        owner = Some(i)
                    } else if d == best {
                        owner = None
                    }
                }
                if let Some(i) = owner {
                    areas[i] += 1;
                    if x == xmin || x == xmax || y == ymin || y == ymax {
                        infinite[i] = true
                    }
                }
            }
        }
        return areas
            .iter()
            .enumerate()
            .filter(|(i, _)| !infinite[*i])
            .map(|(_, a)| *a)
            .max()
            .unwrap_or(0);
    }
    if threshold <= 0 {
        return 0;
    }
    let minimum: i64 = ps
        .iter()
        .map(|p| (p.0 - xs[xs.len() / 2]).abs() + (p.1 - ys[ys.len() / 2]).abs())
        .sum();
    if minimum >= threshold {
        return 0;
    }
    // Outside this margin, one axis alone reaches the threshold.
    let margin = (threshold - 1) / ps.len() as i64;
    let mut yc: Vec<i64> = (ymin - margin..=ymax + margin)
        .map(|y| ys.iter().map(|p| (y - p).abs()).sum())
        .collect();
    yc.sort();
    (xmin - margin..=xmax + margin)
        .map(|x| {
            let c: i64 = xs.iter().map(|p| (x - p).abs()).sum();
            yc.partition_point(|v| *v < threshold - c) as i64
        })
        .sum()
}
