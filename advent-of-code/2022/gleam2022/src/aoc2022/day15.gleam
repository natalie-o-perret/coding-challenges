import aoc2022/util as u
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order

type Sensor {
  Sensor(x: Int, y: Int, radius: Int, bx: Int, by: Int)
}

fn parse(s: String) -> List(Sensor) {
  u.lines(s)
  |> list.map(fn(line) {
    let assert [x, y, a, b] = u.numbers(line)
    Sensor(x, y, int.absolute_value(x - a) + int.absolute_value(y - b), a, b)
  })
}

fn merge(
  ranges: List(#(Int, Int)),
  out: List(#(Int, Int)),
) -> List(#(Int, Int)) {
  case ranges, out {
    [], _ -> list.reverse(out)
    [#(a, b), ..rest], [#(c, d), ..tail] if a <= d + 1 ->
      merge(rest, [#(c, int.max(b, d)), ..tail])
    [range, ..rest], _ -> merge(rest, [range, ..out])
  }
}

fn coverage(
  sensors: List(Sensor),
  row: Int,
  bound: Option(Int),
) -> List(#(Int, Int)) {
  sensors
  |> list.filter_map(fn(s) {
    let reach = s.radius - int.absolute_value(s.y - row)
    let #(a, b) = case bound {
      None -> #(s.x - reach, s.x + reach)
      Some(n) -> #(int.max(0, s.x - reach), int.min(n, s.x + reach))
    }
    case reach >= 0 && a <= b {
      True -> Ok(#(a, b))
      False -> Error(Nil)
    }
  })
  |> list.sort(fn(a, b) {
    case int.compare(a.0, b.0) {
      order.Eq -> int.compare(a.1, b.1)
      c -> c
    }
  })
  |> merge([])
}

fn gaps(ranges: List(#(Int, Int)), x: Int, bound: Int) -> List(#(Int, Int)) {
  case ranges {
    [] ->
      case x <= bound {
        True -> [#(x, bound)]
        False -> []
      }
    [#(a, b), ..rest] ->
      case x < a {
        True -> [#(x, a - 1), ..gaps(rest, b + 1, bound)]
        False -> gaps(rest, b + 1, bound)
      }
  }
}

fn search(
  sensors: List(Sensor),
  row: Int,
  bound: Int,
  found: Option(#(Int, Int)),
) -> Int {
  case row > bound {
    True -> {
      let assert Some(#(x, y)) = found
      x * 4_000_000 + y
    }
    False -> {
      let missing = gaps(coverage(sensors, row, Some(bound)), 0, bound)
      let found = case missing {
        [] -> found
        [#(a, b)] -> {
          let assert True = a == b && found == None
          Some(#(a, row))
        }
        _ -> panic as "Non-unique uncovered position"
      }
      search(sensors, row + 1, bound, found)
    }
  }
}

pub fn solve_at(s: String, part: Int, row: Int, bound: Int) -> Int {
  let sensors = parse(s)
  case part {
    1 -> {
      let ranges = coverage(sensors, row, None)
      let total = ranges |> list.map(fn(r) { r.1 - r.0 + 1 }) |> u.sum
      let beacons =
        sensors
        |> list.filter(fn(s) {
          s.by == row && list.any(ranges, fn(r) { r.0 <= s.bx && s.bx <= r.1 })
        })
        |> list.map(fn(s) { s.bx })
        |> u.unique
        |> list.length
      total - beacons
    }
    _ -> search(sensors, 0, bound, None)
  }
}

pub fn solve(s: String, part: Int) -> String {
  solve_at(s, part, 2_000_000, 4_000_000) |> int.to_string
}

pub fn self_test(_part: Int) {
  let assert 4 =
    solve_at("Sensor at x=0, y=0: closest beacon is at x=2, y=0", 1, 0, 2)
  let assert 8_000_002 =
    solve_at("Sensor at x=0, y=0: closest beacon is at x=3, y=0", 2, 0, 2)
  let sample =
    "2 18 -2 15\n9 16 10 16\n13 2 15 3\n12 14 10 16\n10 20 10 16\n14 17 10 16\n8 7 2 10\n2 0 2 10\n0 11 2 10\n20 14 25 17\n17 20 21 22\n16 7 15 3\n14 3 15 3\n20 1 15 3"
  let assert 26 = solve_at(sample, 1, 10, 20)
  let assert 56_000_011 = solve_at(sample, 2, 10, 20)
  Nil
}
