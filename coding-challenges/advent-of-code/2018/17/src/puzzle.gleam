import gleam/int
import gleam/list
import gleam/set
import gleam/string

fn blocked(x, y, clay, settled) {
  set.contains(clay, #(x, y)) || set.contains(settled, #(x, y))
}

fn fill(x, y, ymax, clay, flow, settled) {
  case y > ymax {
    True -> #(False, flow, settled)
    False ->
      case blocked(x, y, clay, settled) {
        True -> #(True, flow, settled)
        False -> {
          let flow = set.insert(flow, #(x, y))
          let #(supported, flow, settled) =
            fill(x, y + 1, ymax, clay, flow, settled)
          case supported {
            False -> #(False, flow, settled)
            True -> {
              let #(left, lc, flow, settled) =
                scan(x, y, -1, ymax, clay, flow, settled)
              let #(right, rc, flow, settled) =
                scan(x, y, 1, ymax, clay, flow, settled)
              let settled = case lc && rc {
                True ->
                  int.range(left, right + 1, settled, fn(s, n) {
                    set.insert(s, #(n, y))
                  })
                False -> settled
              }
              #(lc && rc, flow, settled)
            }
          }
        }
      }
  }
}

fn scan(x, y, direction, ymax, clay, flow, settled) {
  case set.contains(clay, #(x + direction, y)) {
    True -> #(x, True, flow, settled)
    False -> {
      let n = x + direction
      let flow = set.insert(flow, #(n, y))
      let #(supported, flow, settled) =
        fill(n, y + 1, ymax, clay, flow, settled)
      case supported {
        True -> scan(n, y, direction, ymax, clay, flow, settled)
        False -> #(n, False, flow, settled)
      }
    }
  }
}

pub fn solve(source: String) -> #(Int, Int) {
  let clay =
    source
    |> string.trim
    |> string.split("\n")
    |> list.fold(set.new(), fn(clay, line) {
      let assert [fixed, varying] =
        line |> string.trim_end |> string.split(", ")
      let assert [a, fs] = string.split(fixed, "=")
      let assert [b, range] = string.split(varying, "=")
      let assert True = { a == "x" && b == "y" } || { a == "y" && b == "x" }
      let assert Ok(f) = int.parse(fs)
      let assert [ls, hs] = string.split(range, "..")
      let assert Ok(lo) = int.parse(ls)
      let assert Ok(hi) = int.parse(hs)
      let assert True = f >= 0 && lo >= 0 && hi >= lo
      int.range(lo, hi + 1, clay, fn(c, n) {
        set.insert(c, case a {
          "x" -> #(f, n)
          _ -> #(n, f)
        })
      })
    })
  let ys = clay |> set.to_list |> list.map(fn(p) { p.1 })
  let assert Ok(ymin) = list.reduce(ys, int.min)
  let assert Ok(ymax) = list.reduce(ys, int.max)
  let #(_, flow, settled) = fill(500, 0, ymax, clay, set.new(), set.new())
  let count = fn(s) {
    s
    |> set.to_list
    |> list.count(fn(p: #(Int, Int)) { p.1 >= ymin && p.1 <= ymax })
  }
  #(count(flow), count(settled))
}

pub fn check() {
  let assert #(4, 0) = solve("x=498, y=1..2\nx=501, y=1..3\ny=3, x=500..501")
  let assert #(57, 29) =
    solve(
      "x=495, y=2..7\ny=7, x=495..501\nx=501, y=3..7\nx=498, y=2..4\nx=506, y=1..2\nx=498, y=10..13\nx=504, y=10..13\ny=13, x=498..504",
    )
  let assert #(2, 0) = solve("y=2, x=499..501")
  let assert #(8, 2) = solve("x=499, y=1..3\nx=501, y=1..3\ny=3, x=499..501")
}
