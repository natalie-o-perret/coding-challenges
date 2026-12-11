import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list

type Point =
  #(Int, Int, Int)

fn adjacent(p: Point) -> List(Point) {
  [
    #(p.0 + 1, p.1, p.2),
    #(p.0 - 1, p.1, p.2),
    #(p.0, p.1 + 1, p.2),
    #(p.0, p.1 - 1, p.2),
    #(p.0, p.1, p.2 + 1),
    #(p.0, p.1, p.2 - 1),
  ]
}

fn flood(
  frontier: List(Point),
  seen: dict.Dict(Point, Nil),
  cubes: dict.Dict(Point, Nil),
  low: Point,
  high: Point,
  area: Int,
) -> Int {
  case frontier {
    [] -> area
    _ -> {
      let neighbors = list.flat_map(frontier, adjacent)
      let area = area + list.count(neighbors, dict.has_key(cubes, _))
      let next =
        neighbors
        |> u.unique
        |> list.filter(fn(p) {
          !dict.has_key(seen, p)
          && !dict.has_key(cubes, p)
          && p.0 >= low.0
          && p.1 >= low.1
          && p.2 >= low.2
          && p.0 <= high.0
          && p.1 <= high.1
          && p.2 <= high.2
        })
      flood(
        next,
        list.fold(next, seen, fn(seen, p) { dict.insert(seen, p, Nil) }),
        cubes,
        low,
        high,
        area,
      )
    }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let points =
    u.lines(s)
    |> list.map(fn(line) {
      let assert [x, y, z] = u.numbers(line)
      #(x, y, z)
    })
    |> u.unique
  let cubes = list.map(points, fn(p) { #(p, Nil) }) |> dict.from_list
  case part {
    1 ->
      points
      |> list.map(fn(p) {
        list.count(adjacent(p), fn(q) { !dict.has_key(cubes, q) })
      })
      |> u.sum
    _ -> {
      let xs = list.map(points, fn(p) { p.0 })
      let ys = list.map(points, fn(p) { p.1 })
      let zs = list.map(points, fn(p) { p.2 })
      let low = #(u.minimum(xs) - 1, u.minimum(ys) - 1, u.minimum(zs) - 1)
      let high = #(u.maximum(xs) + 1, u.maximum(ys) + 1, u.maximum(zs) + 1)
      flood([low], dict.from_list([#(low, Nil)]), cubes, low, high, 0)
    }
  }
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert "10" = solve("0,0,0\n1,0,0", part)
  Nil
}
