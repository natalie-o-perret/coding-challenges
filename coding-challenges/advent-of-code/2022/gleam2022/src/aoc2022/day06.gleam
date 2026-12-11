import aoc2022/util as u
import gleam/int
import gleam/list
import gleam/string

fn marker(chars: List(String), n: Int, offset: Int) -> Int {
  let assert True = list.length(chars) >= n
  case list.length(u.unique(list.take(chars, n))) == n {
    True -> offset + n
    False -> marker(list.drop(chars, 1), n, offset + 1)
  }
}

pub fn solve(s: String, part: Int) -> String {
  marker(
    string.to_graphemes(string.trim(s)),
    case part {
      1 -> 4
      _ -> 14
    },
    0,
  )
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("mjqjpqmgbljsphdztnvjfqwrcgsmlb", part)
    == case part {
      1 -> "7"
      _ -> "19"
    }
  Nil
}
