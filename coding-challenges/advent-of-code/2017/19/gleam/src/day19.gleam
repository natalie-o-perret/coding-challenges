import gleam/dict.{type Dict}
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub fn trace(source: String) -> #(String, Int) {
  let rows = string.split(string.replace(source, "\r", ""), "\n")
  let assert [first, ..] = rows
  let entrances =
    first
    |> string.to_graphemes
    |> list.index_map(fn(c, x) { #(c, x) })
    |> list.filter(fn(p) { p.0 == "|" })
  let assert [#(_, x)] = entrances
  let grid =
    rows
    |> list.index_map(fn(row, y) {
      row |> string.to_graphemes |> list.index_map(fn(c, x) { #(#(x, y), c) })
    })
    |> list.flatten
    |> dict.from_list
  walk(grid, x, 0, 0, 1, 0, [], set.new())
}

fn at(grid: Dict(#(Int, Int), String), x: Int, y: Int) -> String {
  dict.get(grid, #(x, y)) |> result.unwrap(" ")
}

fn walk(
  grid: Dict(#(Int, Int), String),
  x: Int,
  y: Int,
  dx: Int,
  dy: Int,
  steps: Int,
  letters: List(String),
  seen: Set(#(Int, Int, Int, Int)),
) -> #(String, Int) {
  let cell = at(grid, x, y)
  case cell {
    " " -> #(letters |> list.reverse |> string.concat, steps)
    _ -> {
      let state = #(x, y, dx, dy)
      let assert False = set.contains(seen, state) as "Cyclic path"
      let #(a, b) = case cell {
        "+" -> {
          let assert [turn] =
            [#(dy, dx), #(-dy, -dx)]
            |> list.filter(fn(p) { at(grid, x + p.0, y + p.1) != " " })
            as "Ambiguous junction"
          turn
        }
        _ -> #(dx, dy)
      }
      let next_letters = case cell {
        "|" | "-" | "+" -> letters
        _ -> {
          let assert True = string.uppercase(cell) != string.lowercase(cell)
            as "Invalid path cell"
          [cell, ..letters]
        }
      }
      walk(
        grid,
        x + a,
        y + b,
        a,
        b,
        steps + 1,
        next_letters,
        set.insert(seen, state),
      )
    }
  }
}
