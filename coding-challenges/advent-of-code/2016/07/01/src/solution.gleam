import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn at(items: List(a), index: Int) -> a {
  case items, index {
    [v, ..], 0 -> v
    [_, ..rest], n if n > 0 -> at(rest, n - 1)
    _, _ -> panic as "index out of bounds"
  }
}

fn chunks(
  chars: List(String),
  inside: Bool,
  current: List(String),
  result: List(#(String, Bool)),
) -> List(#(String, Bool)) {
  case chars {
    [] -> {
      let assert False = inside
      let assert True = current != []
      list.reverse([
        #(current |> list.reverse |> string.join(""), inside),
        ..result
      ])
    }
    [c, ..rest] if c == "[" || c == "]" -> {
      let assert True =
        current != []
        && c
        == case inside {
          True -> "]"
          False -> "["
        }
      chunks(rest, !inside, [], [
        #(current |> list.reverse |> string.join(""), inside),
        ..result
      ])
    }
    [c, ..rest] -> {
      let assert True = string.contains("abcdefghijklmnopqrstuvwxyz", c)
      chunks(rest, inside, [c, ..current], result)
    }
  }
}

fn abba(chars: List(String)) -> Bool {
  case chars {
    [a, b, c, d, ..rest] ->
      a == d && b == c && a != b || abba([b, c, d, ..rest])
    _ -> False
  }
}

fn abas(chars: List(String)) -> List(String) {
  case chars {
    [a, b, c, ..rest] -> {
      let tail = abas([b, c, ..rest])
      case a == c && a != b {
        True -> [b <> a <> b, ..tail]
        False -> tail
      }
    }
    _ -> []
  }
}

fn solve(source: String, part: Int) -> String {
  source
  |> string.trim
  |> string.split("\n")
  |> list.filter(fn(line) {
    let parts = chunks(string.to_graphemes(string.trim(line)), False, [], [])
    let outside =
      parts |> list.filter(fn(p) { !p.1 }) |> list.map(fn(p) { p.0 })
    let inside = parts |> list.filter(fn(p) { p.1 }) |> list.map(fn(p) { p.0 })
    case part {
      1 ->
        list.any(outside, fn(c) { abba(string.to_graphemes(c)) })
        && !list.any(inside, fn(c) { abba(string.to_graphemes(c)) })
      _ ->
        list.any(outside, fn(c) {
          list.any(abas(string.to_graphemes(c)), fn(bab) {
            list.any(inside, fn(c) { string.contains(c, bab) })
          })
        })
    }
  })
  |> list.length
  |> int.to_string
}

pub fn main() {
  let assert True =
    solve(
      "abba[mnop]qrst\nabcd[bddb]xyyx\naaaa[qwer]tyui\nioxxoj[asdfgh]zxcvbn\naba[bab]xyz\nxyx[xyx]xyx\naaa[kek]eke\nzazbz[bzb]cdb",
      1,
    )
    == at(["2", "3"], 1 - 1)
  io.println("Gleam: " <> solve(aoc.read_input(), 1))
}
