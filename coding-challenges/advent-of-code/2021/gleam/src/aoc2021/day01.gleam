import aoc2021/util as u
import gleam/list

pub fn solve(text: String, window: Int) -> Int {
  let xs = u.lines(text) |> list.map(u.number)
  list.map2(xs, list.drop(xs, window), fn(a, b) { b > a })
  |> list.filter(fn(x) { x })
  |> list.length
}

pub fn check() {
  let assert 2 = solve("1\n2\n1\n4", 1)
  let assert 1 = solve("1\n2\n1\n4", 3)
}
