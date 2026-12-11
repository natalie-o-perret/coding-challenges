import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

type Point =
  #(Int, Int)

type Vector =
  #(Int, Int, Int)

type Orientation {
  Orientation(right: Vector, down: Vector, normal: Vector)
}

fn neg(v: Vector) -> Vector {
  #(-v.0, -v.1, -v.2)
}

fn direction(n: Int) -> Point {
  case n {
    0 -> #(1, 0)
    1 -> #(0, 1)
    2 -> #(-1, 0)
    _ -> #(0, -1)
  }
}

fn add(a: Point, b: Point) -> Point {
  #(a.0 + b.0, a.1 + b.1)
}

fn folded(o: Orientation, d: Int) -> Orientation {
  case d {
    0 -> Orientation(neg(o.normal), o.down, o.right)
    1 -> Orientation(o.right, neg(o.normal), o.down)
    2 -> Orientation(o.normal, o.down, neg(o.right))
    _ -> Orientation(o.right, o.normal, neg(o.down))
  }
}

fn orient(
  frontier: List(Point),
  faces: List(Point),
  orientations: dict.Dict(Point, Orientation),
) -> dict.Dict(Point, Orientation) {
  case frontier {
    [] -> {
      let assert 6 = dict.size(orientations)
      let assert 6 =
        dict.values(orientations)
        |> list.map(fn(o) { o.normal })
        |> u.unique
        |> list.length
      orientations
    }
    [face, ..rest] -> {
      let assert Ok(o) = dict.get(orientations, face)
      let #(frontier, orientations) =
        list.fold(u.range(0, 3), #(rest, orientations), fn(state, d) {
          let next = add(face, direction(d))
          case list.contains(faces, next) {
            False -> state
            True -> {
              let expected = folded(o, d)
              case dict.get(state.1, next) {
                Ok(existing) -> {
                  let assert True = existing == expected
                  state
                }
                Error(_) -> #(
                  [next, ..state.0],
                  dict.insert(state.1, next, expected),
                )
              }
            }
          }
        })
      orient(frontier, faces, orientations)
    }
  }
}

fn side(area: Int, n: Int) -> Int {
  case n * n >= area {
    True -> {
      let assert True = n * n == area
      n
    }
    False -> side(area, n + 1)
  }
}

fn cube_step(
  p: Point,
  d: Int,
  size: Int,
  orientations: dict.Dict(Point, Orientation),
) -> #(Point, Int) {
  let face = #(p.0 / size, p.1 / size)
  let assert Ok(o) = dict.get(orientations, face)
  let normal = case d {
    0 -> o.right
    1 -> o.down
    2 -> neg(o.right)
    _ -> neg(o.down)
  }
  let assert Ok(#(target, to)) =
    dict.to_list(orientations)
    |> list.find(fn(pair) { pair.1.normal == normal })
  let moving = neg(o.normal)
  let assert Ok(facing) =
    u.find_index([to.right, to.down, neg(to.right), neg(to.down)], fn(v) {
      v == moving
    })
  let tangent = case d % 2 {
    0 -> o.down
    _ -> o.right
  }
  let target_tangent = case facing % 2 {
    0 -> to.down
    _ -> to.right
  }
  let offset = case d % 2 {
    0 -> p.1 % size
    _ -> p.0 % size
  }
  let offset = case tangent == target_tangent {
    True -> offset
    False -> {
      let assert True = tangent == neg(target_tangent)
      size - 1 - offset
    }
  }
  let local = case facing {
    0 -> #(0, offset)
    1 -> #(offset, 0)
    2 -> #(size - 1, offset)
    _ -> #(offset, size - 1)
  }
  #(#(target.0 * size + local.0, target.1 * size + local.1), facing)
}

fn flat_step(p: Point, d: Int, board: dict.Dict(Point, String)) -> Point {
  let line =
    dict.keys(board)
    |> list.filter(fn(q) {
      case d % 2 {
        0 -> q.1 == p.1
        _ -> q.0 == p.0
      }
    })
  let coordinates =
    list.map(line, fn(q) {
      case d % 2 {
        0 -> q.0
        _ -> q.1
      }
    })
  case d {
    0 -> #(u.minimum(coordinates), p.1)
    1 -> #(p.0, u.minimum(coordinates))
    2 -> #(u.maximum(coordinates), p.1)
    _ -> #(p.0, u.maximum(coordinates))
  }
}

fn walk(
  p: Point,
  d: Int,
  n: Int,
  board: dict.Dict(Point, String),
  part: Int,
  size: Int,
  orientations: dict.Dict(Point, Orientation),
) -> #(Point, Int) {
  case n {
    0 -> #(p, d)
    _ -> {
      let next = add(p, direction(d))
      let #(next, facing) = case dict.has_key(board, next) {
        True -> #(next, d)
        False ->
          case part {
            1 -> #(flat_step(p, d, board), d)
            _ -> cube_step(p, d, size, orientations)
          }
      }
      let assert Ok(cell) = dict.get(board, next)
      case cell {
        "#" -> #(p, d)
        "." -> walk(next, facing, n - 1, board, part, size, orientations)
        _ -> panic as "Invalid tile"
      }
    }
  }
}

fn tokens(
  chars: List(String),
  number: String,
  out: List(String),
) -> List(String) {
  case chars {
    [] ->
      list.reverse(case number {
        "" -> out
        _ -> [number, ..out]
      })
    [c, ..rest] ->
      case c {
        "L" | "R" ->
          tokens(rest, "", [
            c,
            ..case number {
              "" -> out
              _ -> [number, ..out]
            }
          ])
        _ -> {
          let assert Ok(_) = int.parse(c)
          tokens(rest, number <> c, out)
        }
      }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let assert [drawing, path] = string.split(s, "\n\n")
  let board =
    drawing
    |> string.split("\n")
    |> list.index_map(fn(row, y) {
      row
      |> string.to_graphemes
      |> list.index_map(fn(c, x) { #(#(x, y), c) })
      |> list.filter(fn(cell) { cell.1 != " " })
    })
    |> list.flatten
    |> dict.from_list
  let x_offset = dict.keys(board) |> list.map(fn(p) { p.0 }) |> u.minimum
  let board =
    dict.to_list(board)
    |> list.map(fn(cell) { #(#(cell.0.0 - x_offset, cell.0.1), cell.1) })
    |> dict.from_list
  let size = case part {
    1 -> 1
    _ -> {
      let assert 0 = dict.size(board) % 6
      side(dict.size(board) / 6, 1)
    }
  }
  let orientations = case part {
    1 -> dict.new()
    _ -> {
      let faces =
        dict.keys(board)
        |> list.map(fn(p) { #(p.0 / size, p.1 / size) })
        |> u.unique
      let assert [first, ..] = faces
      orient(
        [first],
        faces,
        dict.from_list([
          #(first, Orientation(#(1, 0, 0), #(0, 1, 0), #(0, 0, 1))),
        ]),
      )
    }
  }
  let x =
    dict.to_list(board)
    |> list.filter(fn(c) { c.0.1 == 0 && c.1 == "." })
    |> list.map(fn(c) { c.0.0 })
    |> u.minimum
  let #(p, facing) =
    list.fold(
      tokens(string.to_graphemes(string.trim(path)), "", []),
      #(#(x, 0), 0),
      fn(state, token) {
        case token {
          "L" -> #(state.0, u.modulo(state.1 - 1, 4))
          "R" -> #(state.0, { state.1 + 1 } % 4)
          _ ->
            walk(
              state.0,
              state.1,
              u.number(token),
              board,
              part,
              size,
              orientations,
            )
        }
      },
    )
  { 1000 * { p.1 + 1 } + 4 * { p.0 + x_offset + 1 } + facing } |> int.to_string
}

pub fn self_test(part: Int) {
  let assert "5031" =
    solve(
      "        ...#\n        .#..\n        #...\n        ....\n...#.......#\n........#...\n..#....#....\n..........#.\n        ...#....\n        .....#..\n        .#......\n        ......#.\n\n10R5L5R10L4R5L5",
      2,
    )
  let assert "1016" =
    solve(
      "   ..\n   ..\n ......\n ......\n   ..\n   ..\n   ..\n   ..\n\n8R8L",
      part,
    )
  Nil
}
