import aoc2022/util as u
import gleam/int
import gleam/list
import gleam/string

pub fn solve(s: String, part: Int) -> String {
  let sacks = u.lines(s) |> list.map(string.to_graphemes)
  let groups = case part {
    1 ->
      list.map(sacks, fn(sack) {
        let n = list.length(sack) / 2
        [list.take(sack, n), list.drop(sack, n)]
      })
    _ -> u.chunks(sacks, 3)
  }
  groups
  |> list.map(fn(group) {
    let assert [first, ..rest] = group
    let assert [common] =
      first
      |> u.unique
      |> list.filter(fn(c) { list.all(rest, fn(xs) { list.contains(xs, c) }) })
    let assert Ok(n) =
      u.find_index(
        string.to_graphemes(
          "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ",
        ),
        fn(c) { c == common },
      )
    n + 1
  })
  |> u.sum
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("aa\naa\naa", part)
    == case part {
      1 -> "3"
      _ -> "1"
    }
  Nil
}
