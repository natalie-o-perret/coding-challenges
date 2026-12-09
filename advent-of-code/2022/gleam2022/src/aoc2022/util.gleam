import gleam/dict
import gleam/int
import gleam/list
import gleam/string

pub fn lines(s: String) -> List(String) {
  string.trim(s) |> string.split("\n")
}

pub fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}

pub fn at(xs: List(a), index: Int) -> a {
  let assert Ok(x) = xs |> list.drop(index) |> list.first
  x
}

pub fn sum(xs: List(Int)) -> Int {
  list.fold(xs, 0, fn(a, b) { a + b })
}

pub fn product(xs: List(Int)) -> Int {
  list.fold(xs, 1, fn(a, b) { a * b })
}

pub fn modulo(a: Int, b: Int) -> Int {
  { a % b + b } % b
}

pub fn sign(a: Int) -> Int {
  case a {
    0 -> 0
    _ if a > 0 -> 1
    _ -> -1
  }
}

pub fn unique(xs: List(a)) -> List(a) {
  xs |> list.map(fn(x) { #(x, Nil) }) |> dict.from_list |> dict.keys
}

pub fn maximum(xs: List(Int)) -> Int {
  let assert [x, ..rest] = xs
  list.fold(rest, x, int.max)
}

pub fn minimum(xs: List(Int)) -> Int {
  let assert [x, ..rest] = xs
  list.fold(rest, x, int.min)
}

pub fn numbers(s: String) -> List(Int) {
  scan(string.to_graphemes(s), "", [])
}

fn scan(chars: List(String), current: String, out: List(Int)) -> List(Int) {
  case chars {
    [] ->
      list.reverse(case current {
        "" | "-" -> out
        _ -> [number(current), ..out]
      })
    [c, ..rest] ->
      case int.parse(c) {
        Ok(_) -> scan(rest, current <> c, out)
        Error(_) -> {
          let out = case current {
            "" | "-" -> out
            _ -> [number(current), ..out]
          }
          scan(
            rest,
            case c {
              "-" -> "-"
              _ -> ""
            },
            out,
          )
        }
      }
  }
}

pub fn chunks(xs: List(a), n: Int) -> List(List(a)) {
  case xs {
    [] -> []
    _ -> [list.take(xs, n), ..chunks(list.drop(xs, n), n)]
  }
}

pub fn range(low: Int, high: Int) -> List(Int) {
  case low > high {
    True -> []
    False -> [low, ..range(low + 1, high)]
  }
}

pub fn find_index(xs: List(a), predicate: fn(a) -> Bool) -> Result(Int, Nil) {
  find_index_loop(xs, predicate, 0)
}

fn find_index_loop(
  xs: List(a),
  predicate: fn(a) -> Bool,
  index: Int,
) -> Result(Int, Nil) {
  case xs {
    [] -> Error(Nil)
    [x, ..rest] ->
      case predicate(x) {
        True -> Ok(index)
        False -> find_index_loop(rest, predicate, index + 1)
      }
  }
}
