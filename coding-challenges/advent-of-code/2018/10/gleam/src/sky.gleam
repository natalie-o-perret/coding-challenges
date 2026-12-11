import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn range(lo: Int, hi: Int) -> List(Int) {
  int.range(lo, hi + 1, [], fn(acc, i) { [i, ..acc] }) |> list.reverse
}

pub type Point {
  Point(x: Int, y: Int, vx: Int, vy: Int)
}

fn pair(text: String) -> #(Int, Int) {
  let assert [a, b] = string.split(text, ",")
  let assert Ok(a) = int.parse(string.trim(a))
  let assert Ok(b) = int.parse(string.trim(b))
  #(a, b)
}

pub fn parse(text: String) -> List(Point) {
  list.map(string.split(string.trim(text), "\n"), fn(line) {
    let rest = string.drop_start(string.trim(line), 10)
    let assert True = string.starts_with(string.trim(line), "position=<")
    let assert Ok(#(position, velocity)) =
      string.split_once(rest, "> velocity=<")
    let assert True = string.ends_with(velocity, ">")
    let #(x, y) = pair(position)
    let #(vx, vy) = pair(string.drop_end(velocity, 1))
    Point(x, y, vx, vy)
  })
}

fn axis(p: Point, a: Int) -> #(Int, Int) {
  case a {
    0 -> #(p.x, p.vx)
    _ -> #(p.y, p.vy)
  }
}

fn bounds(points: List(Point), t: Int) -> #(Int, Int, Int, Int) {
  let assert [first, ..] = points
  let x = first.x + first.vx * t
  let y = first.y + first.vy * t
  list.fold(points, #(x, x, y, y), fn(b, p) {
    let #(x0, x1, y0, y1) = b
    let x = p.x + p.vx * t
    let y = p.y + p.vy * t
    #(int.min(x0, x), int.max(x1, x), int.min(y0, y), int.max(y1, y))
  })
}

fn area(points: List(Point), t: Int) -> Int {
  let #(x0, x1, y0, y1) = bounds(points, t)
  { x1 - x0 + 1 } * { y1 - y0 + 1 }
}

fn floor_div(a: Int, b: Int) -> Int {
  let q = a / b
  case a % b != 0 && { a < 0 } != { b < 0 } {
    True -> q - 1
    False -> q
  }
}

fn intervals(
  cuts: List(Int),
  points: List(Point),
  candidates: List(Int),
) -> List(Int) {
  case cuts {
    [lo, hi, ..rest] -> {
      let candidates = case hi - lo > 2 {
        False -> candidates
        True -> {
          let a0 = area(points, lo)
          let a1 = area(points, lo + 1)
          let a2 = area(points, lo + 2)
          let a = { a2 - 2 * a1 + a0 } / 2
          let b = a1 - a0 - a
          case a > 0 {
            False -> candidates
            True -> {
              let v = floor_div(0 - b, 2 * a)
              [
                int.max(lo, int.min(hi, lo + v)),
                int.max(lo, int.min(hi, lo + v + 1)),
                ..candidates
              ]
            }
          }
        }
      }
      intervals([hi, ..rest], points, candidates)
    }
    _ -> candidates
  }
}

pub fn alignment(points: List(Point)) -> Int {
  let cuts =
    list.fold(points, dict.from_list([#(0, Nil)]), fn(cuts, p) {
      list.fold(points, cuts, fn(cuts, q) {
        list.fold([0, 1], cuts, fn(cuts, a) {
          let #(pos, vel) = axis(p, a)
          let #(other, speed) = axis(q, a)
          case vel == speed {
            True -> cuts
            False -> {
              let t = floor_div(other - pos, vel - speed)
              case t >= 0 {
                True -> cuts |> dict.insert(t, Nil) |> dict.insert(t + 1, Nil)
                False -> cuts
              }
            }
          }
        })
      })
    })
    |> dict.keys
    |> list.sort(int.compare)
  list.fold(intervals(cuts, points, cuts), 0, fn(best, t) {
    let current = area(points, t)
    let previous = area(points, best)
    case current < previous || { current == previous && t < best } {
      True -> t
      False -> best
    }
  })
}

pub fn render(points: List(Point), time: Int) -> String {
  let #(x0, x1, y0, y1) = bounds(points, time)
  let occupied =
    points
    |> list.map(fn(p) { #(#(p.x + p.vx * time, p.y + p.vy * time), Nil) })
    |> dict.from_list
  range(y0, y1)
  |> list.map(fn(y) {
    range(x0, x1)
    |> list.map(fn(x) {
      case dict.has_key(occupied, #(x, y)) {
        True -> "#"
        False -> "."
      }
    })
    |> string.concat
  })
  |> string.join("\n")
}

pub fn checks() {
  let assert 20 = alignment([Point(0, 0, 0, 0), Point(4, 40, -1, -2)])
  let p = [Point(0, 0, 1, 0), Point(2_000_000_000, 0, -1, 0)]
  let assert 1_000_000_000 = alignment(p)
  let assert "#" = render(p, 1_000_000_000)
  let assert 0 = alignment([Point(0, 0, 0, 0), Point(2, 2, 0, 0)])
}
