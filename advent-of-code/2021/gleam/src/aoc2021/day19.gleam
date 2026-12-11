import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

type Point =
  #(Int, Int, Int)

type Rotation =
  #(List(Int), List(Int))

fn rotations() -> List(Rotation) {
  let permutations = [
    #([0, 1, 2], 1),
    #([0, 2, 1], -1),
    #([1, 0, 2], -1),
    #([1, 2, 0], 1),
    #([2, 0, 1], 1),
    #([2, 1, 0], -1),
  ]
  list.flat_map(permutations, fn(p) {
    list.flat_map([-1, 1], fn(x) {
      list.flat_map([-1, 1], fn(y) {
        list.filter_map([-1, 1], fn(z) {
          case x * y * z * p.1 == 1 {
            True -> Ok(#(p.0, [x, y, z]))
            False -> Error(Nil)
          }
        })
      })
    })
  })
}

fn rotate(p: Point, r: Rotation) -> Point {
  let values = [p.0, p.1, p.2]
  let xyz = list.map2(r.0, r.1, fn(i, s) { u.at(values, i) * s })
  let assert [x, y, z] = xyz
  #(x, y, z)
}

fn plus(a: Point, b: Point) -> Point {
  #(a.0 + b.0, a.1 + b.1, a.2 + b.2)
}

fn minus(a: Point, b: Point) -> Point {
  #(a.0 - b.0, a.1 - b.1, a.2 - b.2)
}

fn align(
  known: Dict(Point, Nil),
  points: List(Point),
) -> Result(#(Point, Dict(Point, Nil)), Nil) {
  list.find_map(rotations(), fn(rotation) {
    let rotated = list.map(points, fn(p) { rotate(p, rotation) })
    let shifts =
      list.flat_map(dict.keys(known), fn(a) {
        list.map(rotated, fn(b) { minus(a, b) })
      })
      |> u.frequencies
    list.find_map(dict.to_list(shifts), fn(shift) {
      case shift.1 >= 12 {
        False -> Error(Nil)
        True -> {
          let moved = list.map(rotated, fn(p) { plus(p, shift.0) }) |> u.set
          let overlap =
            dict.keys(moved)
            |> list.filter(fn(p) { dict.has_key(known, p) })
            |> list.length
          case overlap >= 12 {
            True -> Ok(#(shift.0, moved))
            False -> Error(Nil)
          }
        }
      }
    })
  })
}

fn locate(
  known: Dict(Point, Nil),
  positions: List(Point),
  remaining: List(List(Point)),
) -> #(Dict(Point, Nil), List(Point)) {
  case remaining {
    [] -> #(known, positions)
    _ -> {
      let indexed = list.index_map(remaining, fn(p, i) { #(i, p) })
      let assert Ok(#(index, position, moved)) =
        list.find_map(indexed, fn(p) {
          case align(known, p.1) {
            Ok(#(position, moved)) -> Ok(#(p.0, position, moved))
            Error(_) -> Error(Nil)
          }
        })
      let rest =
        list.filter(indexed, fn(p) { p.0 != index }) |> list.map(fn(p) { p.1 })
      locate(dict.merge(known, moved), [position, ..positions], rest)
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let scanners =
    u.blocks(text)
    |> list.map(fn(block) {
      let assert [header, ..rows] = u.lines(block)
      let assert True =
        u.matches(header, "--- scanner [0-9]+ ---") && rows != []
      let points =
        list.map(rows, fn(line) {
          let assert True = u.matches(line, "-?[0-9]+,-?[0-9]+,-?[0-9]+")
          let assert [x, y, z] = u.ints(line)
          #(x, y, z)
        })
      let assert True = list.length(points) == list.length(list.unique(points))
      points
    })
  let assert [first, ..rest] = scanners
  let #(known, positions) = locate(u.set(first), [#(0, 0, 0)], rest)
  case part {
    1 -> dict.size(known)
    _ ->
      list.fold(positions, 0, fn(best, a) {
        list.fold(positions, best, fn(best, b) {
          int.max(
            best,
            int.absolute_value(a.0 - b.0)
              + int.absolute_value(a.1 - b.1)
              + int.absolute_value(a.2 - b.2),
          )
        })
      })
  }
}

pub fn check() {
  let assert 24 =
    rotations()
    |> list.map(fn(r) { rotate(#(1, 2, 3), r) })
    |> list.unique
    |> list.length
  let points = u.range(0, 11) |> list.map(fn(n) { #(n, n * n, n * n * n % 17) })
  let known = u.set(points)
  let shifted = list.map(points, fn(p) { minus(p, #(30, -40, 100)) })
  let assert Ok(#(_, moved)) = align(known, shifted)
  let assert True = moved == known
  list.each(rotations(), fn(r) {
    let assert Ok(#(_, moved)) =
      align(known, list.map(shifted, fn(p) { rotate(p, r) }))
    let assert True = moved == known
  })
  let reflected = list.map(points, fn(p) { #(-p.0, p.1, p.2) })
  let assert Error(Nil) = align(known, reflected)
  let format = fn(p: Point) {
    string.join(
      [int.to_string(p.0), int.to_string(p.1), int.to_string(p.2)],
      ",",
    )
  }
  let text =
    "--- scanner 0 ---\r\n"
    <> string.join(list.map(points, format), "\r\n")
    <> "\r\n\r\n--- scanner 1 ---\r\n"
    <> string.join(list.map(shifted, format), "\r\n")
    <> "\r\n"
  let assert 12 = solve(text, 1)
  let assert 170 = solve(text, 2)
}
