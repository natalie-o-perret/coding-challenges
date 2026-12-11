use std::fs;

#[derive(Clone, Copy)]
struct Racer {
    speed: i64,
    flying: i64,
    resting: i64,
}

fn parse(source: &str) -> Result<Vec<Racer>, &'static str> {
    source.lines().filter(|line| !line.trim().is_empty()).map(|line| {
        let words: Vec<_> = line.split_whitespace().collect();
        match words.as_slice() {
            [_, "can", "fly", speed, "km/s", "for", flying, "seconds,", "but", "then", "must", "rest", "for", resting, "seconds."] => Ok(Racer {
                speed: speed.parse().map_err(|_| "Invalid speed")?,
                flying: flying.parse().map_err(|_| "Invalid flying time")?,
                resting: resting.parse().map_err(|_| "Invalid resting time")?,
            }),
            _ => Err("Invalid reindeer"),
        }
    }).collect()
}

fn distance(racer: &Racer, seconds: i64) -> i64 {
    let cycle = racer.flying + racer.resting;
    racer.speed * (seconds / cycle * racer.flying + racer.flying.min(seconds % cycle))
}

fn winning_distance(racers: &[Racer], seconds: i64) -> Result<i64, &'static str> {
    if seconds < 0
        || racers.is_empty()
        || racers
            .iter()
            .any(|r| r.speed < 0 || r.flying <= 0 || r.resting < 0)
    {
        return Err("Invalid race");
    }
    Ok(racers.iter().map(|r| distance(r, seconds)).max().unwrap())
}

fn main() {
    let sample = parse("Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.").unwrap();
    assert_eq!(winning_distance(&sample, 1000), Ok(1120));
    assert_eq!(winning_distance(&sample, 2503), Ok(2660));
    assert_eq!(winning_distance(&sample, 0), Ok(0));
    assert_eq!(distance(&sample[0], 10), 140);
    assert_eq!(distance(&sample[0], 137), 140);
    assert_eq!(
        winning_distance(
            &[Racer {
                speed: 2,
                flying: 1,
                resting: 0
            }],
            3
        ),
        Ok(6)
    );
    assert!(winning_distance(&[], 1).is_err());
    assert!(winning_distance(&sample, -1).is_err());
    assert!(winning_distance(
        &[Racer {
            speed: 1,
            flying: 0,
            resting: 1
        }],
        1
    )
    .is_err());
    let racers = parse(&fs::read_to_string("../input.txt").expect("Cannot read input"))
        .expect("Invalid input");
    println!(
        "Rust: {}",
        winning_distance(&racers, 2503).expect("Invalid race")
    );
}
