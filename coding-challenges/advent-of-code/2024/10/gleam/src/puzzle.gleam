import gleam/dict
import gleam/int
import gleam/list
import gleam/set
import gleam/string

fn ends(grid, p, h) {
  case h == 9 {
    True -> [p]
    False -> {
      let #(x, y) = p
      [#(x + 1, y), #(x - 1, y), #(x, y + 1), #(x, y - 1)]
      |> list.filter(fn(q) { dict.get(grid, q) == Ok(h + 1) })
      |> list.flat_map(fn(q) { ends(grid, q, h + 1) })
    }
  }
}

pub fn solve(source: String, ratings: Bool) -> Int {
  let rows = source |> string.trim_end |> string.split("\n")
  let assert [first, ..] = rows
  let width = string.length(first)
  let assert True = width > 0
  let grid =
    rows
    |> list.index_map(fn(row, y) {
      let row = string.trim_end(row)
      let assert True = string.length(row) == width
      row
      |> string.to_graphemes
      |> list.index_map(fn(c, x) {
        let assert Ok(h) = int.parse(c)
        #(#(x, y), h)
      })
    })
    |> list.flatten
    |> dict.from_list
  grid
  |> dict.to_list
  |> list.filter(fn(p) { p.1 == 0 })
  |> list.fold(0, fn(total, p) {
    let peaks = ends(grid, p.0, 0)
    total
    + case ratings {
      True -> list.length(peaks)
      False -> peaks |> set.from_list |> set.size
    }
  })
}

pub fn check() {
  let assert 1 = solve("0123456789", False)
  let assert 1 = solve("0123456789", True)
  let assert 0 = solve("000", False)
}
