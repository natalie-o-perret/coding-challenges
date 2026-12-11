import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

const sample = "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3"

const notch = "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4"

const thin = "0,0\n3,0\n3,3\n2,3\n2,1\n1,1\n1,3\n0,3"

const neck = "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10"

type Point =
  #(Int, Int)

fn number(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      list.contains(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
    })
  let assert Ok(v) = int.parse(s)
  let assert True = v <= 1_000_000_000
  v
}

fn axis(values: List(Int)) -> Dict(Int, Int) {
  let sorted = values |> list.unique |> list.sort(int.compare)
  let assert [first, ..] = sorted
  let #(reversed, _) =
    list.fold(sorted, #([first - 1], first - 1), fn(acc, v) {
      let #(xs, last) = acc
      case v > last + 1 {
        True -> #([v, last + 1, ..xs], v)
        False -> #([v, ..xs], v)
      }
    })
  let assert [last, ..] = reversed
  [last + 1, ..reversed]
  |> list.reverse
  |> list.index_map(fn(v, i) { #(v, i) })
  |> dict.from_list
}

fn get(map: Dict(Int, Int), key: Int) -> Int {
  dict.get(map, key) |> result.unwrap(0)
}

fn fill_spans(
  crossings: List(Int),
  grid: Dict(Int, Int),
  row: Int,
  w: Int,
) -> Dict(Int, Int) {
  case crossings {
    [] -> grid
    [left, right, ..rest] -> {
      let grid =
        int.range(left, right + 1, grid, fn(grid, col) {
          dict.insert(grid, row * w + col, 1)
        })
      fill_spans(rest, grid, row, w)
    }
    [_] -> panic as "odd scanline crossings"
  }
}

fn outside_prefix(
  points: List(Point),
) -> #(Dict(Int, Int), Dict(Int, Int), Dict(Int, Int), Int) {
  let assert [first, ..rest] = points
  let n = list.length(points)
  let assert True = n >= 4
  let edges =
    list.zip(points, list.append(rest, [first]))
    |> list.index_map(fn(edge, i) { #(edge, i) })
  list.each(edges, fn(indexed) {
    let #(#(#(x, y), #(xx, yy)), i) = indexed
    let assert True = x == xx || y == yy
    list.each(edges, fn(other) {
      let #(#(#(a, b), #(aa, bb)), j) = other
      case j < i {
        False -> Nil
        True -> {
          let l = int.max(int.min(x, xx), int.min(a, aa))
          let r = int.min(int.max(x, xx), int.max(a, aa))
          let t = int.max(int.min(y, yy), int.min(b, bb))
          let bottom = int.min(int.max(y, yy), int.max(b, bb))
          let adjacent = i == j + 1 || j == 0 && i == n - 1
          let assert True =
            l > r || t > bottom || adjacent && l == r && t == bottom
          Nil
        }
      }
    })
  })
  let xi = axis(list.map(points, fn(p) { p.0 }))
  let yi = axis(list.map(points, fn(p) { p.1 }))
  let w = dict.size(xi)
  let h = dict.size(yi)
  let assert True = w * h <= 4_000_000
  let walls =
    list.fold(edges, dict.new(), fn(grid, edge) {
      let #(#(#(x, y), #(xx, yy)), _) = edge
      let l = int.min(get(xi, x), get(xi, xx))
      let r = int.max(get(xi, x), get(xi, xx))
      let t = int.min(get(yi, y), get(yi, yy))
      let b = int.max(get(yi, y), get(yi, yy))
      int.range(t, b + 1, grid, fn(grid, row) {
        int.range(l, r + 1, grid, fn(grid, col) {
          dict.insert(grid, row * w + col, 1)
        })
      })
    })
  let grid =
    int.range(0, h, walls, fn(grid, row) {
      let crossings =
        edges
        |> list.filter_map(fn(edge) {
          let #(#(#(x, y), #(xx, yy)), _) = edge
          let top = int.min(get(yi, y), get(yi, yy))
          let bottom = int.max(get(yi, y), get(yi, yy))
          case x == xx && top <= row && row < bottom {
            True -> Ok(get(xi, x))
            False -> Error(Nil)
          }
        })
        |> list.sort(int.compare)
      fill_spans(crossings, grid, row, w)
    })
  let stride = w + 1
  let prefix =
    int.range(0, h, dict.new(), fn(p, y) {
      int.range(0, w, p, fn(p, x) {
        let outside = case get(grid, y * w + x) == 0 {
          True -> 1
          False -> 0
        }
        dict.insert(
          p,
          { y + 1 } * stride + x + 1,
          outside
            + get(p, y * stride + x + 1)
            + get(p, { y + 1 } * stride + x)
            - get(p, y * stride + x),
        )
      })
    })
  #(xi, yi, prefix, stride)
}

fn rectangles(
  points: List(Point),
  valid: fn(Point, Point) -> Bool,
  best: Int,
) -> Int {
  case points {
    [] -> best
    [a, ..rest] -> {
      let best =
        list.fold(rest, best, fn(best, b) {
          let area =
            { int.absolute_value(a.0 - b.0) + 1 }
            * { int.absolute_value(a.1 - b.1) + 1 }
          case area > best && valid(a, b) {
            True -> area
            False -> best
          }
        })
      rectangles(rest, valid, best)
    }
  }
}

pub fn solve(source: String, filled: Bool) -> Int {
  let points =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert [x, y] = string.split(string.trim_end(line), ",")
      #(number(x), number(y))
    })
  let n = list.length(points)
  let assert True = n >= 2 && n <= 2000 && list.length(list.unique(points)) == n
  let valid = case filled {
    False -> fn(_, _) { True }
    True -> {
      let #(xi, yi, p, s) = outside_prefix(points)
      fn(a: Point, b: Point) {
        let l = int.min(get(xi, a.0), get(xi, b.0))
        let r = int.max(get(xi, a.0), get(xi, b.0))
        let t = int.min(get(yi, a.1), get(yi, b.1))
        let bottom = int.max(get(yi, a.1), get(yi, b.1))
        get(p, { bottom + 1 } * s + r + 1)
        - get(p, t * s + r + 1)
        - get(p, { bottom + 1 } * s + l)
        + get(p, t * s + l)
        == 0
      }
    }
  }
  rectangles(points, valid, 0)
}

pub fn self_test() {
  let assert 50 = solve(sample, False)
  let assert 24 = solve(sample, True)
  let assert 25 = solve(notch, False)
  let assert 10 = solve(notch, True)
  let assert 16 = solve(thin, True)
  let assert 121 = solve(neck, False)
  let assert 42 = solve(neck, True)
  let assert 1_000_000_002_000_000_001 =
    solve("0,0\n1000000000,0\n1000000000,1000000000\n0,1000000000", True)
  Nil
}
