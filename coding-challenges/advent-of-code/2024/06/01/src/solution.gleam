import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string

fn grid(s: String) -> List(List(String)) {
  let rows =
    string.split(string.trim_end(string.replace(s, "\r", "")), "\n")
    |> list.map(string.to_graphemes)
  let assert [first, ..] = rows
  let assert True =
    !list.is_empty(first)
    && list.all(rows, fn(r) { list.length(r) == list.length(first) })
  rows
}

fn cells(g: List(List(String))) -> List(#(Int, Int, String)) {
  list.index_map(g, fn(row, y) { list.index_map(row, fn(c, x) { #(x, y, c) }) })
  |> list.flatten
}

fn walk(
  walls: set.Set(#(Int, Int)),
  width: Int,
  height: Int,
  x: Int,
  y: Int,
  d: Int,
  block: #(Int, Int),
  seen: set.Set(#(Int, Int, Int)),
  visited: set.Set(#(Int, Int)),
) -> #(Bool, set.Set(#(Int, Int))) {
  case x >= 0 && y >= 0 && x < width && y < height {
    False -> #(False, visited)
    True ->
      case set.contains(seen, #(x, y, d)) {
        True -> #(True, visited)
        False -> {
          let seen = set.insert(seen, #(x, y, d))
          let visited = set.insert(visited, #(x, y))
          let #(dx, dy) = case d {
            0 -> #(0, -1)
            1 -> #(1, 0)
            2 -> #(0, 1)
            _ -> #(-1, 0)
          }
          let nx = x + dx
          let ny = y + dy
          case set.contains(walls, #(nx, ny)) || block == #(nx, ny) {
            True ->
              walk(
                walls,
                width,
                height,
                x,
                y,
                { d + 1 } % 4,
                block,
                seen,
                visited,
              )
            False -> walk(walls, width, height, nx, ny, d, block, seen, visited)
          }
        }
      }
  }
}

pub fn solve(source: String, part2: Bool) -> Int {
  let g = grid(source)
  let points = cells(g)
  let assert [row, ..] = g
  let width = list.length(row)
  let height = list.length(g)
  let walls =
    list.filter(points, fn(p) { p.2 == "#" })
    |> list.map(fn(p) { #(p.0, p.1) })
    |> set.from_list
  let assert True =
    list.all(points, fn(p) { list.contains([".", "#", "^"], p.2) })
  let assert [#(sx, sy, _)] = list.filter(points, fn(p) { p.2 == "^" })
  let #(loops, visited) =
    walk(walls, width, height, sx, sy, 0, #(-1, -1), set.new(), set.new())
  case part2 {
    False -> set.size(visited)
    True ->
      list.length(
        list.filter(points, fn(p) {
          p.2 == "."
          && case set.contains(visited, #(p.0, p.1)) {
            False -> loops
            True ->
              walk(
                walls,
                width,
                height,
                sx,
                sy,
                0,
                #(p.0, p.1),
                set.new(),
                set.new(),
              ).0
          }
        }),
      )
  }
}

pub fn main() {
  let assert 8 =
    solve("......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", False)
  let assert 2 = solve("......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
