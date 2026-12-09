import gleam/dict
import gleam/list
import gleam/set
import gleam/string

fn neighbours(p) {
  let #(x, y) = p
  [#(x + 1, y), #(x - 1, y), #(x, y + 1), #(x, y - 1)]
}

fn flood(pending, region, grid, value) {
  case pending {
    [] -> region
    [p, ..rest] -> {
      let next =
        neighbours(p)
        |> list.filter(fn(q) {
          dict.get(grid, q) == Ok(value) && !set.contains(region, q)
        })
      flood(
        list.append(next, rest),
        list.fold(next, region, set.insert),
        grid,
        value,
      )
    }
  }
}

fn regions(unseen, grid, sides, total) {
  case set.to_list(unseen) {
    [] -> total
    [seed, ..] -> {
      let assert Ok(value) = dict.get(grid, seed)
      let region = flood([seed], set.from_list([seed]), grid, value)
      let boundary =
        region
        |> set.to_list
        |> list.fold(0, fn(total, p) {
          let #(x, y) = p
          total
          + case sides {
            False ->
              neighbours(p) |> list.count(fn(q) { !set.contains(region, q) })
            True ->
              [-1, 1]
              |> list.fold(0, fn(sum, dx) {
                sum
                + {
                  [-1, 1]
                  |> list.count(fn(dy) {
                    let a = set.contains(region, #(x + dx, y))
                    let b = set.contains(region, #(x, y + dy))
                    !a
                    && !b
                    || a
                    && b
                    && !set.contains(region, #(x + dx, y + dy))
                  })
                }
              })
          }
        })
      regions(
        set.difference(unseen, region),
        grid,
        sides,
        total + set.size(region) * boundary,
      )
    }
  }
}

pub fn solve(source: String, sides: Bool) -> Int {
  let rows =
    source |> string.trim_end |> string.split("\n") |> list.map(string.trim_end)
  let assert [first, ..] = rows
  let width = string.length(first)
  let assert True = width > 0
  let grid =
    rows
    |> list.index_map(fn(row, y) {
      let assert True = string.length(row) == width
      row |> string.to_graphemes |> list.index_map(fn(c, x) { #(#(x, y), c) })
    })
    |> list.flatten
    |> dict.from_list
  regions(grid |> dict.keys |> set.from_list, grid, sides, 0)
}

pub fn check() {
  let assert 140 = solve("AAAA\nBBCD\nBBCC\nEEEC", False)
  let assert 80 = solve("AAAA\nBBCD\nBBCC\nEEEC", True)
  let assert 68 = solve("AAA\nABA\nAAA", True)
}
