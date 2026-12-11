import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

pub type Buffer

@external(erlang, "fixed_array", "new")
fn new(size: Int) -> Buffer

@external(erlang, "fixed_array", "get")
fn get(array: Buffer, index: Int) -> Int

@external(erlang, "fixed_array", "set")
fn set(array: Buffer, index: Int, value: Int) -> Nil

fn retreat(before: Buffer, current: Int, steps: Int) -> Int {
  case steps {
    0 -> current
    _ -> retreat(before, get(before, current), steps - 1)
  }
}

fn maximum(scores: Buffer, index: Int, players: Int, best: Int) -> Int {
  case index == players {
    True -> best
    False ->
      maximum(scores, index + 1, players, int.max(best, get(scores, index)))
  }
}

fn play(
  before: Buffer,
  after: Buffer,
  scores: Buffer,
  players: Int,
  last: Int,
  marble: Int,
  current: Int,
) -> Int {
  case marble > last {
    True -> maximum(scores, 0, players, 0)
    False ->
      case marble % 23 {
        0 -> {
          let removed = retreat(before, current, 7)
          let left = get(before, removed)
          let right = get(after, removed)
          let player = { marble - 1 } % players
          set(scores, player, get(scores, player) + marble + removed)
          set(after, left, right)
          set(before, right, left)
          play(before, after, scores, players, last, marble + 1, right)
        }
        _ -> {
          let left = get(after, current)
          let right = get(after, left)
          set(before, marble, left)
          set(after, marble, right)
          set(after, left, marble)
          set(before, right, marble)
          play(before, after, scores, players, last, marble + 1, marble)
        }
      }
  }
}

fn high_score(players: Int, last: Int) -> Int {
  let assert True = players > 0 && last >= 0
  play(new(last + 1), new(last + 1), new(players), players, last, 1, 0)
}

fn solve(source: String) -> Int {
  let assert [p, "players;", "last", "marble", "is", "worth", n, "points"] =
    source |> string.trim |> string.split(" ") |> list.filter(fn(s) { s != "" })
  let assert Ok(players) = int.parse(p)
  let assert Ok(last) = int.parse(n)
  high_score(players, last * 100)
}

pub fn main() {
  let assert 32 = high_score(9, 25)
  let assert 8317 = high_score(10, 1618)
  let assert 146_373 = high_score(13, 7999)
  let assert 22_563 = solve("9 players; last marble is worth 25 points")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
