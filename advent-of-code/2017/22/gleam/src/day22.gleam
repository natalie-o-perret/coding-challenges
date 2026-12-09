import gleam/dict.{type Dict}
import gleam/list
import gleam/result
import gleam/string

pub fn infect(source: String, bursts: Int, evolved: Bool) -> Int {
  let rows =
    source |> string.trim |> string.split("\n") |> list.map(string.trim)
  let n = list.length(rows)
  let assert True = n % 2 == 1 && bursts >= 0
  let nodes =
    rows
    |> list.index_map(fn(row, y) {
      let cells = string.to_graphemes(row)
      let assert True = list.length(cells) == n
      cells
      |> list.index_map(fn(c, x) {
        let assert True = c == "." || c == "#"
        #(#(x - n / 2, y - n / 2), c)
      })
      |> list.filter(fn(p) { p.1 == "#" })
      |> list.map(fn(p) { #(p.0, 2) })
    })
    |> list.flatten
    |> dict.from_list
  walk(nodes, bursts, evolved, 0, 0, 0, 0)
}

fn walk(
  nodes: Dict(#(Int, Int), Int),
  remaining: Int,
  evolved: Bool,
  x: Int,
  y: Int,
  direction: Int,
  answer: Int,
) -> Int {
  case remaining {
    0 -> answer
    _ -> {
      let key = #(x, y)
      let state = dict.get(nodes, key) |> result.unwrap(0)
      let turn = case evolved {
        True -> state - 1
        False ->
          case state {
            2 -> 1
            _ -> -1
          }
      }
      let d = { direction + turn + 4 } % 4
      let next =
        {
          state
          + case evolved {
            True -> 1
            False -> 2
          }
        }
        % 4
      let nodes = case next {
        0 -> dict.delete(nodes, key)
        _ -> dict.insert(nodes, key, next)
      }
      let answer =
        answer
        + case next {
          2 -> 1
          _ -> 0
        }
      let #(dx, dy) = case d {
        0 -> #(0, -1)
        1 -> #(1, 0)
        2 -> #(0, 1)
        _ -> #(-1, 0)
      }
      walk(nodes, remaining - 1, evolved, x + dx, y + dy, d, answer)
    }
  }
}
