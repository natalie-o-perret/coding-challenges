import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

fn indices(n: Int) -> List(Int) {
  int.range(0, n, [], fn(acc, i) { [i, ..acc] }) |> list.reverse
}

fn at(values: List(a), index: Int) -> a {
  let assert Ok(value) = values |> list.drop(index) |> list.first
  value
}

fn pattern(text: String) -> List(String) {
  let rows = string.split(text, "/")
  let n = list.length(rows)
  let assert True =
    n >= 2
    && n <= 4
    && list.all(rows, fn(row) {
      string.length(row) == n
      && list.all(string.to_graphemes(row), fn(c) { c == "." || c == "#" })
    })
    as "Invalid pattern"
  rows
}

fn rotate(rows: List(String)) -> List(String) {
  let n = list.length(rows)
  indices(n)
  |> list.map(fn(y) {
    indices(n)
    |> list.map(fn(x) { string.slice(at(rows, n - 1 - x), y, 1) })
    |> string.concat
  })
}

fn add_variants(
  rows: List(String),
  output: List(String),
  rules: Dict(String, List(String)),
  remaining: Int,
) -> Dict(String, List(String)) {
  case remaining {
    0 -> rules
    _ -> {
      let rules =
        [rows, list.map(rows, string.reverse)]
        |> list.fold(rules, fn(rules, variant) {
          let key = string.join(variant, "/")
          case dict.get(rules, key) {
            Ok(previous) -> {
              let assert True = previous == output
                as "Conflicting symmetric rules"
              Nil
            }
            Error(_) -> Nil
          }
          dict.insert(rules, key, output)
        })
      add_variants(rotate(rows), output, rules, remaining - 1)
    }
  }
}

fn enhance(
  rows: List(String),
  rules: Dict(String, List(String)),
) -> List(String) {
  let n = list.length(rows)
  let b = case n % 2 {
    0 -> 2
    _ -> 3
  }
  indices(n / b)
  |> list.flat_map(fn(by) {
    let blocks =
      indices(n / b)
      |> list.map(fn(bx) {
        let key =
          rows
          |> list.drop(by * b)
          |> list.take(b)
          |> list.map(fn(row) { string.slice(row, bx * b, b) })
          |> string.join("/")
        let assert Ok(replacement) = dict.get(rules, key) as "Missing rule"
        replacement
      })
    indices(b + 1)
    |> list.map(fn(dy) {
      list.map(blocks, fn(block) { at(block, dy) }) |> string.concat
    })
  })
}

fn visit(
  rows: List(String),
  remaining: Int,
  rules: Dict(String, List(String)),
  cache: Dict(#(String, Int), Int),
) -> #(Int, Dict(#(String, Int), Int)) {
  let key = #(string.join(rows, "/"), remaining)
  case dict.get(cache, key) {
    Ok(answer) -> #(answer, cache)
    Error(_) -> {
      let image =
        indices(int.min(remaining, 3))
        |> list.fold(rows, fn(rows, _) { enhance(rows, rules) })
      let #(answer, cache) = case remaining <= 3 {
        True -> #(
          image
            |> string.concat
            |> string.to_graphemes
            |> list.filter(fn(c) { c == "#" })
            |> list.length,
          cache,
        )
        False ->
          indices(3)
          |> list.fold(#(0, cache), fn(total, by) {
            indices(3)
            |> list.fold(total, fn(total, bx) {
              let block =
                image
                |> list.drop(by * 3)
                |> list.take(3)
                |> list.map(fn(row) { string.slice(row, bx * 3, 3) })
              let #(answer, cache) = visit(block, remaining - 3, rules, total.1)
              #(total.0 + answer, cache)
            })
          })
      }
      #(answer, dict.insert(cache, key, answer))
    }
  }
}

pub fn count_pixels(source: String, iterations: Int) -> Int {
  let assert True = iterations >= 0
  let rules =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.fold(dict.new(), fn(rules, line) {
      let assert [left, right] = string.split(line, " => ")
      let rows = pattern(left)
      let output = pattern(right)
      let assert True =
        list.length(rows) <= 3 && list.length(output) == list.length(rows) + 1
      add_variants(rows, output, rules, 4)
    })
  visit([".#.", "..#", "###"], iterations, rules, dict.new()).0
}
