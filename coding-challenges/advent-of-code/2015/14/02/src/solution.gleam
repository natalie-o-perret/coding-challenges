import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

type Racer {
  Racer(speed: Int, flying: Int, resting: Int)
}

fn parse(source: String) -> List(Racer) {
  source
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.filter(fn(line) { line != "" })
  |> list.map(fn(line) {
    let assert [
      _,
      "can",
      "fly",
      speed,
      "km/s",
      "for",
      flying,
      "seconds,",
      "but",
      "then",
      "must",
      "rest",
      "for",
      resting,
      "seconds.",
    ] = string.split(line, " ")
    let assert Ok(speed) = int.parse(speed)
    let assert Ok(flying) = int.parse(flying)
    let assert Ok(resting) = int.parse(resting)
    Racer(speed, flying, resting)
  })
}

fn distance(racer: Racer, seconds: Int) -> Int {
  let cycle = racer.flying + racer.resting
  racer.speed
  * { seconds / cycle * racer.flying + int.min(racer.flying, seconds % cycle) }
}

fn award_points(
  racers: List(Racer),
  seconds: Int,
  points: List(Int),
) -> List(Int) {
  case seconds {
    0 -> points
    _ -> {
      let distances = list.map(racers, fn(r) { distance(r, seconds) })
      let lead = list.fold(distances, 0, int.max)
      let points =
        list.map2(points, distances, fn(point, travelled) {
          case travelled == lead {
            True -> point + 1
            False -> point
          }
        })
      award_points(racers, seconds - 1, points)
    }
  }
}

fn race_points(racers: List(Racer), seconds: Int) -> Result(List(Int), Nil) {
  case
    seconds >= 0
    && racers != []
    && list.all(racers, fn(r) { r.speed >= 0 && r.flying > 0 && r.resting >= 0 })
  {
    False -> Error(Nil)
    True -> Ok(award_points(racers, seconds, list.map(racers, fn(_) { 0 })))
  }
}

pub fn main() {
  let sample =
    parse(
      "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.",
    )
  let assert Ok([312, 689]) = race_points(sample, 1000)
  let assert Ok([945, 1564]) = race_points(sample, 2503)
  let assert Ok([0, 0]) = race_points(sample, 0)
  let assert Ok([5, 5]) = race_points([Racer(2, 1, 1), Racer(2, 1, 1)], 5)
  let assert Error(Nil) = race_points([], 1)
  let assert Error(Nil) = race_points(sample, -1)
  let assert Error(Nil) = race_points([Racer(1, 0, 1)], 1)
  let assert Ok(points) = race_points(parse(aoc.read_input()), 2503)
  io.println("Gleam: " <> int.to_string(list.fold(points, 0, int.max)))
}
