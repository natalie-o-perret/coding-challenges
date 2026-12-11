import gleam/list
import gleam/set
import gleam/string

fn closure(pending, moving, boxes, walls, dx, dy, scale) {
  case pending {
    [] -> Ok(moving)
    [p, ..rest] -> {
      let #(x, y) = p
      case set.contains(walls, p) {
        True -> Error(Nil)
        False -> {
          let box = case
            set.contains(boxes, p),
            scale == 2 && set.contains(boxes, #(x - 1, y))
          {
            True, _ -> Ok(p)
            _, True -> Ok(#(x - 1, y))
            _, _ -> Error(Nil)
          }
          case box {
            Error(_) -> closure(rest, moving, boxes, walls, dx, dy, scale)
            Ok(b) ->
              case set.contains(moving, b) {
                True -> closure(rest, moving, boxes, walls, dx, dy, scale)
                False -> {
                  let #(bx, by) = b
                  let dest =
                    case scale {
                      1 -> [#(bx + dx, by + dy)]
                      _ -> [#(bx + dx, by + dy), #(bx + 1 + dx, by + dy)]
                    }
                    |> list.filter(fn(q) {
                      !{ q.1 == by && q.0 >= bx && q.0 < bx + scale }
                    })
                  closure(
                    list.append(dest, rest),
                    set.insert(moving, b),
                    boxes,
                    walls,
                    dx,
                    dy,
                    scale,
                  )
                }
              }
          }
        }
      }
    }
  }
}

pub fn solve(source: String, wide: Bool) -> Int {
  let assert [grid, moves] =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim
    |> string.split("\n\n")
  let rows = string.split(grid, "\n")
  let assert [first, ..] = rows
  let width = string.length(first)
  let height = list.length(rows)
  let assert True = width > 0
  let scale = case wide {
    True -> 2
    False -> 1
  }
  let cells =
    rows
    |> list.index_map(fn(row, y) {
      let assert True = string.length(row) == width
      row
      |> string.to_graphemes
      |> list.index_map(fn(c, x) {
        let assert True = list.contains(["#", ".", "@", "O"], c)
        let assert True =
          !{ x == 0 || y == 0 || x == width - 1 || y == height - 1 } || c == "#"
        #(#(x * scale, y), c)
      })
    })
    |> list.flatten
  let walls =
    cells
    |> list.filter(fn(c) { c.1 == "#" })
    |> list.flat_map(fn(c) {
      case wide {
        False -> [c.0]
        True -> [c.0, #(c.0.0 + 1, c.0.1)]
      }
    })
    |> set.from_list
  let boxes =
    cells
    |> list.filter(fn(c) { c.1 == "O" })
    |> list.map(fn(c) { c.0 })
    |> set.from_list
  let assert [player] =
    cells |> list.filter(fn(c) { c.1 == "@" }) |> list.map(fn(c) { c.0 })
  let #(boxes, _) =
    moves
    |> string.to_graphemes
    |> list.filter(fn(c) { !list.contains([" ", "\t", "\r", "\n"], c) })
    |> list.fold(#(boxes, player), fn(acc, c) {
      let #(boxes, player) = acc
      let #(dx, dy) = case c {
        "<" -> #(-1, 0)
        ">" -> #(1, 0)
        "^" -> #(0, -1)
        "v" -> #(0, 1)
        _ -> panic as "Invalid move"
      }
      let target = #(player.0 + dx, player.1 + dy)
      case closure([target], set.new(), boxes, walls, dx, dy, scale) {
        Error(_) -> acc
        Ok(moving) -> {
          let shifted =
            moving
            |> set.to_list
            |> list.map(fn(p) { #(p.0 + dx, p.1 + dy) })
            |> set.from_list
          #(set.union(set.difference(boxes, moving), shifted), target)
        }
      }
    })
  boxes |> set.to_list |> list.fold(0, fn(sum, p) { sum + 100 * p.1 + p.0 })
}

pub fn check() {
  let assert 103 = solve("#####\n#@O.#\n#####\n\n>", False)
  let assert 105 = solve("#####\n#@O.#\n#####\n\n>>", True)
  let assert 204 = solve("#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^", True)
}
