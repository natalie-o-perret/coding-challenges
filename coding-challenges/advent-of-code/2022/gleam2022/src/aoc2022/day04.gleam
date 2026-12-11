import aoc2022/util as u
import gleam/int
import gleam/list
import gleam/string

pub fn solve(s: String, part: Int) -> String {
  u.lines(s)
  |> list.count(fn(line) {
    let assert [a, b, c, d] = line |> string.replace("-", ",") |> u.numbers
    case part {
      1 -> a <= c && d <= b || c <= a && b <= d
      _ -> int.max(a, c) <= int.min(b, d)
    }
  })
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert "1" = solve("2-8,3-7\n1-2,4-5", part)
  Nil
}
