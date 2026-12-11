import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/string

type Point =
  #(Int, Int)

type Rays =
  List(#(Point, List(Point)))

fn gcd(x: Int, y: Int) -> Int {
  case y {
    0 -> x
    _ -> gcd(y, x % y)
  }
}

fn direction(a: Point, b: Point) -> Point {
  let dx = b.0 - a.0
  let dy = b.1 - a.1
  let scale = gcd(int.absolute_value(dx), int.absolute_value(dy))
  #(dx / scale, dy / scale)
}

fn visible(points: List(Point), base: Point) -> Int {
  points
  |> list.filter(fn(p) { p != base })
  |> list.map(fn(p) { direction(base, p) })
  |> list.unique
  |> list.length
}

fn half(d: Point) -> Int {
  case d.0 > 0 || d.0 == 0 && d.1 < 0 {
    True -> 0
    False -> 1
  }
}

fn clockwise(a: Point, b: Point) -> order.Order {
  case half(a) == half(b) {
    False -> int.compare(half(a), half(b))
    True -> int.compare(0, a.0 * b.1 - a.1 * b.0)
  }
}

fn distance(a: Point, b: Point) -> Int {
  let dx = a.0 - b.0
  let dy = a.1 - b.1
  dx * dx + dy * dy
}

fn vapor_loop(rays: Rays, next: Rays, count: Int, target: Int) -> Int {
  case rays {
    [] ->
      case next {
        [] -> panic as "not enough asteroids"
        _ -> vapor_loop(list.reverse(next), [], count, target)
      }
    [#(_, []), ..rest] -> vapor_loop(rest, next, count, target)
    [#(d, [p, ..tail]), ..rest] ->
      case count + 1 == target {
        True -> p.0 * 100 + p.1
        False -> vapor_loop(rest, [#(d, tail), ..next], count + 1, target)
      }
  }
}

pub fn vaporize(points: List(Point), base: Point, target: Int) -> Int {
  let rays =
    points
    |> list.filter(fn(p) { p != base })
    |> list.group(fn(p) { direction(base, p) })
    |> dict.to_list
    |> list.map(fn(ray) {
      #(
        ray.0,
        list.sort(ray.1, fn(a, b) {
          int.compare(distance(base, a), distance(base, b))
        }),
      )
    })
    |> list.sort(fn(a, b) { clockwise(a.0, b.0) })
  vapor_loop(rays, [], 0, target)
}

pub fn solve(text: String, part: Int) -> String {
  let rows =
    text |> string.trim |> string.replace("\r", "") |> string.split("\n")
  let assert [first, ..] = rows
  let width = string.length(first)
  let assert True =
    width > 0 && list.all(rows, fn(r) { string.length(r) == width })
  let points =
    rows
    |> list.index_map(fn(row, y) {
      row
      |> string.to_graphemes
      |> list.index_map(fn(c, x) {
        case c {
          "#" -> Ok(#(x, y))
          "." -> Error(Nil)
          _ -> panic as "invalid map"
        }
      })
      |> list.filter_map(fn(x) { x })
    })
    |> list.flatten
  let assert Ok(base) =
    list.reduce(points, fn(a, b) {
      case visible(points, b) > visible(points, a) {
        True -> b
        False -> a
      }
    })
  case part {
    1 -> visible(points, base)
    _ -> vaporize(points, base, 200)
  }
  |> int.to_string
}

pub fn check() -> Bool {
  solve(".#..#\n.....\n#####\n....#\n...##", 1) == "8"
  && vaporize(
    [#(1, 1), #(1, 0), #(2, 1), #(1, 2), #(0, 1), #(1, 3)],
    #(1, 1),
    5,
  )
  == 103
  && vaporize(
    [
      #(0, 0),
      #(2_000_000_000, -1_999_999_999),
      #(1_999_999_999, -1_999_999_998),
    ],
    #(0, 0),
    1,
  )
  == 198_000_000_001
}
