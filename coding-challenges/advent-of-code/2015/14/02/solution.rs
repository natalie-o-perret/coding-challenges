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

fn race_points(racers: &[Racer], seconds: i64) -> Result<Vec<i64>, &'static str> {
    if seconds < 0
        || racers.is_empty()
        || racers
            .iter()
            .any(|r| r.speed < 0 || r.flying <= 0 || r.resting < 0)
    {
        return Err("Invalid race");
    }
    let mut points = vec![0; racers.len()];
    for second in 1..=seconds {
        let lead = racers.iter().map(|r| distance(r, second)).max().unwrap();
        for (racer, points) in racers.iter().zip(&mut points) {
            if distance(racer, second) == lead {
                *points += 1;
            }
        }
    }
    Ok(points)
}

fn main() {
    let sample = parse("Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.").unwrap();
    assert_eq!(race_points(&sample, 1000), Ok(vec![312, 689]));
    assert_eq!(race_points(&sample, 2503), Ok(vec![945, 1564]));
    assert_eq!(race_points(&sample, 0), Ok(vec![0, 0]));
    assert_eq!(
        race_points(
            &[Racer {
                speed: 2,
                flying: 1,
                resting: 1
            }; 2],
            5
        ),
        Ok(vec![5, 5])
    );
    assert!(race_points(&[], 1).is_err());
    assert!(race_points(&sample, -1).is_err());
    assert!(race_points(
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
        race_points(&racers, 2503)
            .expect("Invalid race")
            .iter()
            .max()
            .unwrap()
    );
}
