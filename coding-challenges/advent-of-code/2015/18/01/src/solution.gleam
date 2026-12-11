import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}
import gleam/string

fn advance(
  lights: Set(#(Int, Int)),
  width: Int,
  height: Int,
  corners: Set(#(Int, Int)),
) -> Set(#(Int, Int)) {
  int.range(0, height, corners, fn(next, y) {
    int.range(0, width, next, fn(next, x) {
      let neighbours =
        int.range(-1, 2, 0, fn(count, dy) {
          int.range(-1, 2, count, fn(count, dx) {
            case
              { dx != 0 || dy != 0 } && set.contains(lights, #(x + dx, y + dy))
            {
              True -> count + 1
              False -> count
            }
          })
        })
      case
        neighbours == 3 || { neighbours == 2 && set.contains(lights, #(x, y)) }
      {
        True -> set.insert(next, #(x, y))
        False -> next
      }
    })
  })
}

fn generations(
  lights: Set(#(Int, Int)),
  width: Int,
  height: Int,
  corners: Set(#(Int, Int)),
  steps: Int,
) -> Int {
  case steps {
    0 -> set.size(lights)
    _ ->
      generations(
        advance(lights, width, height, corners),
        width,
        height,
        corners,
        steps - 1,
      )
  }
}

fn solve(source: String, steps: Int, stuck: Bool) -> Result(Int, Nil) {
  let rows =
    source
    |> string.replace("\r\n", "\n")
    |> string.split("\n")
    |> list.reverse
    |> list.drop_while(fn(row) { row == "" })
    |> list.reverse
    |> list.map(string.to_graphemes)
  case rows {
    [] -> Error(Nil)
    [first, ..] -> {
      let width = list.length(first)
      let height = list.length(rows)
      let valid =
        steps >= 0
        && width > 0
        && list.all(rows, fn(row) {
          list.length(row) == width
          && list.all(row, fn(cell) { cell == "#" || cell == "." })
        })
      case valid {
        False -> Error(Nil)
        True -> {
          let corners = case stuck {
            True ->
              set.from_list([
                #(0, 0),
                #(width - 1, 0),
                #(0, height - 1),
                #(width - 1, height - 1),
              ])
            False -> set.new()
          }
          let lights =
            rows
            |> list.index_map(fn(row, y) {
              row |> list.index_map(fn(cell, x) { #(cell, #(x, y)) })
            })
            |> list.flatten
            |> list.filter_map(fn(cell) {
              case cell {
                #("#", coordinate) -> Ok(coordinate)
                _ -> Error(Nil)
              }
            })
            |> set.from_list
            |> set.union(corners)
          Ok(generations(lights, width, height, corners, steps))
        }
      }
    }
  }
}

pub fn main() {
  let sample = ".#.#.#\n...##.\n#....#\n..#...\n#.#..#\n####.."
  let assert Ok(4) = solve(sample, 4, False)
  let assert Ok(17) = solve(sample, 5, True)
  let assert Ok(0) = solve("...\n...\n...", 100, False)
  let assert Ok(4) = solve("...\n...\n...", 100, True)
  let assert Ok(4) = solve("...\n...\n...", 0, True)
  let assert Ok(2) = solve("###\n...", 1, False)
  let assert Ok(1) = solve("###", 1, False)
  let assert Ok(1) = solve(".", 100, True)
  let assert Ok(2) = solve("...", 100, True)
  let assert Ok(2) = solve(".\n.\n.", 100, True)
  let assert Ok(0) = solve("#", 1, False)
  let assert Error(Nil) = solve("", 1, False)
  let assert Error(Nil) = solve("..\n.", 1, False)
  let assert Error(Nil) = solve(".x", 1, False)
  let assert Error(Nil) = solve(" .", 1, False)
  let assert Ok(answer) = solve(aoc.read_input(), 100, False) as "Invalid grid"
  io.println("Gleam: " <> int.to_string(answer))
}
