import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

const commands = ["A", "^", "v", "<", ">"]

fn pad(rows) {
  rows
  |> list.index_map(fn(row, y) {
    row |> string.to_graphemes |> list.index_map(fn(c, x) { #(c, x, y) })
  })
  |> list.flatten
  |> list.filter(fn(k) { k.0 != " " })
}

fn get(d, k) {
  result.unwrap(dict.get(d, k), 1_000_000_000_000_000_000)
}

fn dijkstra(remaining, distances, keys, lower) {
  case remaining {
    [] -> distances
    [first, ..rest] -> {
      let state =
        list.fold(rest, first, fn(best, v) {
          case get(distances, v) < get(distances, best) {
            True -> v
            False -> best
          }
        })
      let #(p, last) = state
      let assert Ok(#(_, x, y)) = list.first(list.drop(keys, p))
      let distances =
        list.fold(
          [#("^", 0, -1), #("v", 0, 1), #("<", -1, 0), #(">", 1, 0)],
          distances,
          fn(d, move) {
            let #(c, dx, dy) = move
            keys
            |> list.index_map(fn(k, q) { #(q, k) })
            |> list.fold(d, fn(d, k) {
              let #(q, #(_, u, v)) = k
              case u == x + dx && v == y + dy {
                False -> d
                True ->
                  dict.insert(
                    d,
                    #(q, c),
                    int.min(
                      get(d, #(q, c)),
                      get(d, state) + get(lower, #(last, c)),
                    ),
                  )
              }
            })
          },
        )
      dijkstra(
        list.filter(remaining, fn(v) { v != state }),
        distances,
        keys,
        lower,
      )
    }
  }
}

fn costs(keys, lower) {
  let states =
    keys
    |> list.index_map(fn(_, i) { list.map(commands, fn(c) { #(i, c) }) })
    |> list.flatten
  keys
  |> list.index_map(fn(k, source) { #(source, k) })
  |> list.fold(dict.new(), fn(out, k) {
    let #(source, #(a, _, _)) = k
    let d =
      dijkstra(states, dict.from_list([#(#(source, "A"), 0)]), keys, lower)
    keys
    |> list.index_map(fn(k, target) { #(target, k) })
    |> list.fold(out, fn(out, k) {
      let #(target, #(b, _, _)) = k
      let n =
        list.map(commands, fn(c) {
          get(d, #(target, c)) + get(lower, #(c, "A"))
        })
        |> list.fold(1_000_000_000_000_000_000, int.min)
      dict.insert(out, #(a, b), n)
    })
  })
}

pub fn solve(text: String, depth: Int) -> Int {
  let lower =
    list.flat_map(commands, fn(a) {
      list.map(commands, fn(b) { #(#(a, b), 1) })
    })
    |> dict.from_list
  let lower =
    int.range(0, depth, lower, fn(lower, _) {
      costs(pad([" ^A", "<v>"]), lower)
    })
  let numeric = costs(pad(["789", "456", "123", " 0A"]), lower)
  string.split(string.trim(text), "\n")
  |> list.fold(0, fn(total, raw) {
    let code = string.trim(raw)
    let digits = string.drop_end(code, 1)
    let assert True =
      string.ends_with(code, "A")
      && digits != ""
      && list.all(string.to_graphemes(digits), fn(c) {
        list.contains(string.to_graphemes("0123456789"), c)
      })
    let assert Ok(value) = int.parse(digits)
    let #(_, n) =
      string.to_graphemes(code)
      |> list.fold(#("A", 0), fn(acc, c) {
        #(c, acc.1 + get(numeric, #(acc.0, c)))
      })
    total + value * n
  })
}
