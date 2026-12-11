import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

@external(erlang, "file", "get_cwd")
fn cwd() -> Result(List(Int), Nil)

fn stretch(value: String, rounds: Int) -> String {
  case rounds {
    0 -> value
    _ -> stretch(aoc.md5(value), rounds - 1)
  }
}

fn runs(chars: List(String), triple: String, quints) {
  case chars {
    [] -> #(triple, quints)
    [a, ..rest] -> {
      let #(same, tail) = list.split_while(rest, fn(c) { c == a })
      let n = 1 + list.length(same)
      let triple = case triple == "" && n >= 3 {
        True -> a
        False -> triple
      }
      let quints = case n >= 5 {
        True -> dict.insert(quints, a, Nil)
        False -> quints
      }
      runs(tail, triple, quints)
    }
  }
}

fn digest(salt: String, index: Int, rounds: Int) {
  stretch(salt <> int.to_string(index), rounds)
  |> string.to_graphemes
  |> runs("", dict.new())
}

fn add(counts, quints, delta) {
  list.fold(dict.keys(quints), counts, fn(counts, c) {
    let n = case dict.get(counts, c) {
      Ok(n) -> n
      Error(_) -> 0
    }
    dict.insert(counts, c, n + delta)
  })
}

fn search(salt, rounds, needed, index, found, window, counts) {
  let assert Ok(#(triple, _)) = dict.get(window, index)
  let hits = case dict.get(counts, triple) {
    Ok(n) -> n
    Error(_) -> 0
  }
  let found = case hits > 0 {
    True -> found + 1
    False -> found
  }
  case found == needed {
    True -> index
    False -> {
      let assert Ok(#(_, outgoing)) = dict.get(window, index + 1)
      let next = digest(salt, index + 1001, rounds)
      let counts = add(counts, outgoing, -1) |> add(next.1, 1)
      let window = dict.delete(window, index) |> dict.insert(index + 1001, next)
      search(salt, rounds, needed, index + 1, found, window, counts)
    }
  }
}

fn solve(source: String, rounds: Int, needed: Int) -> Int {
  let salt = string.trim(source)
  let assert True = salt != "" && rounds > 0 && needed > 0
  let window =
    int.range(0, 1001, dict.new(), fn(window, i) {
      dict.insert(window, i, digest(salt, i, rounds))
    })
  let counts =
    int.range(1, 1001, dict.new(), fn(counts, i) {
      let assert Ok(#(_, quints)) = dict.get(window, i)
      add(counts, quints, 1)
    })
  search(salt, rounds, needed, 0, 0, window, counts)
}

pub fn main() {
  let assert 39 = solve("abc", 1, 1)
  let assert 10 = solve("abc", 2017, 1)
  let assert Ok(path) = cwd()
  let rounds = case list.reverse(path) {
    [50, 48, 47, ..] -> 2017
    _ -> 1
  }
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), rounds, 64)))
}
