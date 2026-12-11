use std::collections::BTreeMap;
pub const SAMPLE:&str="[1518-11-03 00:09] wakes up\n[1518-11-01 00:00] Guard #10 begins shift\n[1518-11-01 00:05] falls asleep\n[1518-11-01 00:07] wakes up\n[1518-11-02 00:00] Guard #99 begins shift\n[1518-11-02 00:08] falls asleep\n[1518-11-02 00:09] wakes up\n[1518-11-03 00:00] Guard #99 begins shift\n[1518-11-03 00:08] falls asleep";
fn stamp(line: &str) -> (String, usize, usize, String) {
    assert!(line.is_ascii() && line.len() > 19);
    let b = line.as_bytes();
    assert!(
        b[0] == b'['
            && b[5] == b'-'
            && b[8] == b'-'
            && b[11] == b' '
            && b[14] == b':'
            && &b[17..19] == b"] "
    );
    let num = |s: &str| {
        assert!(s.bytes().all(|c| c.is_ascii_digit()));
        s.parse::<usize>().unwrap()
    };
    let (year, month, day, hour, minute) = (
        num(&line[1..5]),
        num(&line[6..8]),
        num(&line[9..11]),
        num(&line[12..14]),
        num(&line[15..17]),
    );
    assert!(year > 0 && (1..=12).contains(&month) && hour < 24 && minute < 60);
    let leap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
    let days = [
        31,
        if leap { 29 } else { 28 },
        31,
        30,
        31,
        30,
        31,
        31,
        30,
        31,
        30,
        31,
    ];
    assert!(day > 0 && day <= days[month - 1]);
    (line[1..17].into(), hour, minute, line[19..].into())
}
pub fn solve(source: &str, part: u8) -> i64 {
    let mut events: Vec<_> = source
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|l| stamp(l.trim()))
        .collect();
    events.sort();
    assert!(!events.is_empty());
    let mut counts: BTreeMap<i64, [i64; 60]> = BTreeMap::new();
    let mut guard = 0;
    let mut asleep: Option<(String, usize)> = None;
    let mut previous = String::new();
    for (time, hour, minute, event) in events {
        assert!(time != previous, "Duplicate timestamp");
        previous = time.clone();
        if let Some(id) = event
            .strip_prefix("Guard #")
            .and_then(|s| s.strip_suffix(" begins shift"))
        {
            assert!(id.bytes().all(|c| c.is_ascii_digit()));
            let id = id.parse::<i64>().unwrap();
            assert!(id > 0 && id <= 1_000_000_000 && asleep.is_none());
            guard = id;
            counts.entry(id).or_insert([0; 60]);
        } else if event == "falls asleep" {
            assert!(guard != 0 && asleep.is_none() && hour == 0);
            asleep = Some((time[..10].into(), minute));
        } else if event == "wakes up" {
            let (date, start) = asleep.take().expect("Invalid wake transition");
            assert!(hour == 0 && date == time[..10] && start < minute);
            for m in start..minute {
                counts.get_mut(&guard).unwrap()[m] += 1;
            }
        } else {
            panic!("Invalid event")
        }
    }
    assert!(asleep.is_none(), "Unfinished sleep");
    if part == 1 {
        let (&g, ms) = counts
            .iter()
            .min_by_key(|(g, ms)| (-ms.iter().sum::<i64>(), **g))
            .unwrap();
        let m = (0..60).min_by_key(|&m| (-ms[m], m)).unwrap();
        g * m as i64
    } else {
        let (_, g, m) = counts
            .iter()
            .flat_map(|(&g, ms)| (0..60).map(move |m| (-ms[m], g, m)))
            .min()
            .unwrap();
        g * m as i64
    }
}
