import gleam/dict
import gleam/int
import gleam/list
import gleam/set
import gleam/string

fn modulo(a, b) {
  let r = a % b
  case r < 0 {
    True -> r + b
    False -> r
  }
}

fn relax(front, back, dist, cells, reverse) {
  case front {
    [] ->
      case back {
        [] -> dist
        _ -> relax(list.reverse(back), [], dist, cells, reverse)
      }
    [#(state, score), ..rest] -> {
      case dict.get(dist, state) == Ok(score) {
        False -> relax(rest, back, dist, cells, reverse)
        True -> {
          let #(x, y, d) = state
          let #(dx, dy) = case d {
            0 -> #(1, 0)
            1 -> #(0, 1)
            2 -> #(-1, 0)
            _ -> #(0, -1)
          }
          let sign = case reverse {
            True -> -1
            False -> 1
          }
          let next = [
            #(#(x, y, modulo(d + 1, 4)), score + 1000),
            #(#(x, y, modulo(d - 1, 4)), score + 1000),
            #(#(x + sign * dx, y + sign * dy, d), score + 1),
          ]
          let #(dist, back) =
            list.fold(next, #(dist, back), fn(acc, entry) {
              let #(s, n) = entry
              let #(dist, back) = acc
              let improves = case dict.get(dist, s) {
                Error(_) -> True
                Ok(old) -> n < old
              }
              case improves && set.contains(cells, #(s.0, s.1)) {
                True -> #(dict.insert(dist, s, n), [entry, ..back])
                False -> acc
              }
            })
          relax(rest, back, dist, cells, reverse)
        }
      }
    }
  }
}

fn distances(cells, seeds, reverse) {
  let entries = list.map(seeds, fn(s) { #(s, 0) })
  relax(entries, [], dict.from_list(entries), cells, reverse)
}

pub fn solve(source: String, tiles: Bool) -> Int {
  let rows =
    source |> string.trim_end |> string.split("\n") |> list.map(string.trim_end)
  let assert [first, ..] = rows
  let width = string.length(first)
  let assert True = width > 0
  let grid =
    rows
    |> list.index_map(fn(row, y) {
      let assert True = string.length(row) == width
      row
      |> string.to_graphemes
      |> list.index_map(fn(c, x) {
        let assert True = list.contains(["#", ".", "S", "E"], c)
        #(#(x, y), c)
      })
    })
    |> list.flatten
  let assert [start] =
    grid |> list.filter(fn(c) { c.1 == "S" }) |> list.map(fn(c) { c.0 })
  let assert [end] =
    grid |> list.filter(fn(c) { c.1 == "E" }) |> list.map(fn(c) { c.0 })
  let cells =
    grid
    |> list.filter(fn(c) { c.1 != "#" })
    |> list.map(fn(c) { c.0 })
    |> set.from_list
  let forward = distances(cells, [#(start.0, start.1, 0)], False)
  let reachable =
    [0, 1, 2, 3]
    |> list.filter_map(fn(d) { dict.get(forward, #(end.0, end.1, d)) })
    |> list.sort(int.compare)
  let assert [best, ..] = reachable
  case tiles {
    False -> best
    True -> {
      let backward =
        distances(
          cells,
          list.map([0, 1, 2, 3], fn(d) { #(end.0, end.1, d) }),
          True,
        )
      forward
      |> dict.to_list
      |> list.filter(fn(entry) {
        case dict.get(backward, entry.0) {
          Ok(n) -> n + entry.1 == best
          Error(_) -> False
        }
      })
      |> list.map(fn(entry) { #(entry.0.0, entry.0.1) })
      |> set.from_list
      |> set.size
    }
  }
}

pub fn check() {
  let assert 2 = solve("#####\n#S.E#\n#####", False)
  let assert 2002 = solve("#####\n#E.S#\n#####", False)
  let assert 12 = solve("#######\n#.....#\n#S#.#E#\n#.....#\n#######", True)
}
