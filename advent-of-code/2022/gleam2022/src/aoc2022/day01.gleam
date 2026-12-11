import aoc2022/util as u
import gleam/int
import gleam/list
import gleam/string

pub fn solve(s: String, part: Int) -> String {
  s
  |> string.trim
  |> string.split("\n\n")
  |> list.map(fn(group) { group |> u.lines |> list.map(u.number) |> u.sum })
  |> list.sort(int.compare)
  |> list.reverse
  |> list.take(case part {
    1 -> 1
    _ -> 3
  })
  |> u.sum
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("1\n2\n\n7\n\n5", part)
    == case part {
      1 -> "7"
      _ -> "15"
    }
  Nil
}
