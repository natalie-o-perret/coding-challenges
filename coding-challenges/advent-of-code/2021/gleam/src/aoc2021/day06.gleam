import aoc2021/util as u
import gleam/int
import gleam/list
import gleam/string

fn grow(counts: List(Int), days: Int) -> Int {
  case days {
    0 -> int.sum(counts)
    _ -> {
      let assert [born, ..rest] = counts
      let next = list.append(rest, [born])
      grow(u.put(next, 6, u.at(next, 6) + born), days - 1)
    }
  }
}

pub fn solve(text: String, days: Int) -> Int {
  let assert True = u.matches(string.trim(text), "[0-8](,[0-8])*")
  let fish = u.ints(text) |> u.frequencies
  grow(list.map(u.range(0, 8), fn(n) { u.get(fish, n, 0) }), days)
}

pub fn check() {
  let assert 26 = solve("3,4,3,1,2", 18)
  let assert 26_984_457_539 = solve("3,4,3,1,2", 256)
}
