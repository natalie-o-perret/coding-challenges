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

fn winning_distance(racers: List(Racer), seconds: Int) -> Result(Int, Nil) {
  case
    seconds >= 0
    && racers != []
    && list.all(racers, fn(r) { r.speed >= 0 && r.flying > 0 && r.resting >= 0 })
  {
    False -> Error(Nil)
    True ->
      Ok(
        list.fold(racers, 0, fn(best, r) { int.max(best, distance(r, seconds)) }),
      )
  }
}

pub fn main() {
  let sample =
    parse(
      "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.",
    )
  let assert Ok(1120) = winning_distance(sample, 1000)
  let assert Ok(2660) = winning_distance(sample, 2503)
  let assert Ok(0) = winning_distance(sample, 0)
  let assert 140 = distance(Racer(14, 10, 127), 10)
  let assert 140 = distance(Racer(14, 10, 127), 137)
  let assert Ok(6) = winning_distance([Racer(2, 1, 0)], 3)
  let assert Error(Nil) = winning_distance([], 1)
  let assert Error(Nil) = winning_distance(sample, -1)
  let assert Error(Nil) = winning_distance([Racer(1, 0, 1)], 1)
  let assert Ok(answer) = winning_distance(parse(aoc.read_input()), 2503)
  io.println("Gleam: " <> int.to_string(answer))
}
