import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

fn points(source: String) -> List(#(Int, Int)) {
  let ps =
    source
    |> string.split("\n")
    |> list.filter(fn(l) { string.trim(l) != "" })
    |> list.map(fn(l) {
      let assert [x, y] = string.split(l, ",")
      let assert Ok(x) = int.parse(string.trim(x))
      let assert Ok(y) = int.parse(string.trim(y))
      let assert True =
        int.absolute_value(x) <= 1_000_000_000
        && int.absolute_value(y) <= 1_000_000_000
      #(x, y)
    })
  let assert True = ps != [] && list.length(list.unique(ps)) == list.length(ps)
  ps
}

fn distance(a: #(Int, Int), b: #(Int, Int)) -> Int {
  int.absolute_value(a.0 - b.0) + int.absolute_value(a.1 - b.1)
}

fn trim_costs(ys: List(Int), count: Int, limit: Int) -> #(List(Int), Int) {
  case ys {
    [y, ..rest] if y >= limit -> trim_costs(rest, count - 1, limit)
    _ -> #(ys, count)
  }
}

fn pairs(
  xs: List(Int),
  ys: List(Int),
  count: Int,
  threshold: Int,
  total: Int,
) -> Int {
  case xs {
    [] -> total
    [x, ..rest] -> {
      let #(ys, count) = trim_costs(ys, count, threshold - x)
      pairs(rest, ys, count, threshold, total + count)
    }
  }
}

pub fn solve(source: String, part: Int, threshold: Int) -> Int {
  let ps = points(source)
  let xs = list.map(ps, fn(p) { p.0 }) |> list.sort(int.compare)
  let ys = list.map(ps, fn(p) { p.1 }) |> list.sort(int.compare)
  let assert Ok(xmin) = list.first(xs)
  let assert Ok(xmax) = list.last(xs)
  let assert Ok(ymin) = list.first(ys)
  let assert Ok(ymax) = list.last(ys)
  case part == 1 {
    True -> {
      let indexed = list.index_map(ps, fn(p, i) { #(i, p) })
      let #(areas, infinite) =
        int.range(ymin, ymax + 1, #(dict.new(), dict.new()), fn(state, y) {
          int.range(xmin, xmax + 1, state, fn(state, x) {
            let #(best, owners) =
              list.fold(indexed, #(9_999_999_999, []), fn(acc, p) {
                let d = distance(#(x, y), p.1)
                case d < acc.0, d == acc.0 {
                  True, _ -> #(d, [p.0])
                  _, True -> #(d, [p.0, ..acc.1])
                  _, _ -> acc
                }
              })
            let _ = best
            case owners {
              [i] -> {
                let areas =
                  dict.insert(
                    state.0,
                    i,
                    result.unwrap(dict.get(state.0, i), 0) + 1,
                  )
                let infinite = case
                  x == xmin || x == xmax || y == ymin || y == ymax
                {
                  True -> dict.insert(state.1, i, True)
                  False -> state.1
                }
                #(areas, infinite)
              }
              _ -> state
            }
          })
        })
      dict.to_list(areas)
      |> list.fold(0, fn(best, entry) {
        case dict.has_key(infinite, entry.0) {
          True -> best
          False -> int.max(best, entry.1)
        }
      })
    }
    False -> {
      let assert Ok(mx) = list.first(list.drop(xs, list.length(ps) / 2))
      let assert Ok(my) = list.first(list.drop(ys, list.length(ps) / 2))
      let minimum =
        list.fold(ps, 0, fn(total, p) { total + distance(p, #(mx, my)) })
      case threshold <= minimum {
        True -> 0
        False -> {
          // Outside this margin, one axis alone reaches the threshold.
          let margin = { threshold - 1 } / list.length(ps)
          let xc =
            int.range(xmin - margin, xmax + margin + 1, [], fn(costs, x) {
              [
                list.fold(xs, 0, fn(sum, p) { sum + int.absolute_value(x - p) }),
                ..costs
              ]
            })
            |> list.sort(int.compare)
          let yc =
            int.range(ymin - margin, ymax + margin + 1, [], fn(costs, y) {
              [
                list.fold(ys, 0, fn(sum, p) { sum + int.absolute_value(y - p) }),
                ..costs
              ]
            })
            |> list.sort(int.compare)
            |> list.reverse
          pairs(xc, yc, list.length(yc), threshold, 0)
        }
      }
    }
  }
}
