import gleam/int
import gleam/list
import gleam/string

fn lower(s: String) -> Bool {
  s != ""
  && list.all(string.to_graphemes(s), fn(c) {
    string.contains("abcdefghijklmnopqrstuvwxyz", c)
  })
}

fn number(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      string.contains("0123456789", c)
    })
  let assert Ok(n) = int.parse(s)
  n
}

pub fn solve(text: String, part: Int) -> Int {
  text
  |> string.trim_end
  |> string.split("\n")
  |> list.fold(0, fn(total, raw) {
    let assert [policy, password] = string.split(string.trim_end(raw), ": ")
    let assert [bounds, letter] = string.split(policy, " ")
    let assert [lo, hi] = string.split(bounds, "-")
    let lo = number(lo)
    let hi = number(hi)
    let chars = string.to_graphemes(password)
    let assert True =
      string.length(letter) == 1
      && lower(letter)
      && lower(password)
      && lo >= 1
      && lo <= hi
      && { part == 1 || hi <= list.length(chars) }
    let valid = case part {
      1 -> {
        let n = list.count(chars, fn(c) { c == letter })
        lo <= n && n <= hi
      }
      _ -> {
        let assert Ok(a) = list.first(list.drop(chars, lo - 1))
        let assert Ok(b) = list.first(list.drop(chars, hi - 1))
        { a == letter } != { b == letter }
      }
    }
    total
    + case valid {
      True -> 1
      False -> 0
    }
  })
}
