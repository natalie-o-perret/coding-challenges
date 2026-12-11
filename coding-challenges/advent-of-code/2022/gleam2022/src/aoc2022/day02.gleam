import aoc2022/util as u
import gleam/int
import gleam/list
import gleam/string

pub fn solve(s: String, part: Int) -> String {
  u.lines(s)
  |> list.map(fn(line) {
    let assert [a, b] = string.split(line, " ")
    let opponent = case a {
      "A" -> 0
      "B" -> 1
      "C" -> 2
      _ -> panic as "Invalid opponent"
    }
    let code = case b {
      "X" -> 0
      "Y" -> 1
      "Z" -> 2
      _ -> panic as "Invalid move"
    }
    let mine = case part {
      1 -> code
      _ -> u.modulo(opponent + code - 1, 3)
    }
    mine
    + 1
    + case u.modulo(mine - opponent, 3) {
      0 -> 3
      1 -> 6
      _ -> 0
    }
  })
  |> u.sum
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("A Y\nB X\nC Z", part)
    == case part {
      1 -> "15"
      _ -> "12"
    }
  Nil
}
