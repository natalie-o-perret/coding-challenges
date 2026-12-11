import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Point =
  #(Int, Int)

type Placement {
  Placement(shape: Int, mask: Int)
}

type Failed =
  Set(#(Int, List(Int)))

fn normalise(cells: List(Point)) -> List(Point) {
  let assert Ok(first) = list.first(cells)
  let left = list.fold(cells, first.0, fn(n, p) { int.min(n, p.0) })
  let top = list.fold(cells, first.1, fn(n, p) { int.min(n, p.1) })
  cells
  |> list.map(fn(p) { #(p.0 - left, p.1 - top) })
  |> list.sort(fn(a, b) {
    case int.compare(a.0, b.0) {
      order.Eq -> int.compare(a.1, b.1)
      other -> other
    }
  })
}

fn turns(shape: List(Point), count: Int) -> List(List(Point)) {
  case count {
    0 -> []
    _ -> [
      normalise(shape),
      ..turns(list.map(shape, fn(p) { #(-p.1, p.0) }), count - 1)
    ]
  }
}

fn orientations(shape: List(Point)) -> List(List(Point)) {
  list.append(
    turns(shape, 4),
    turns(list.map(shape, fn(p) { #(p.0, -p.1) }), 4),
  )
  |> list.unique
}

fn placements(shape: List(Point), width: Int, height: Int) -> List(Int) {
  orientations(shape)
  |> list.flat_map(fn(variant) {
    let w = list.fold(variant, 0, fn(n, p) { int.max(n, p.0 + 1) })
    let h = list.fold(variant, 0, fn(n, p) { int.max(n, p.1 + 1) })
    case w > width || h > height {
      True -> []
      False ->
        int.range(0, height - h + 1, with: [], run: fn(masks, y) {
          int.range(0, width - w + 1, with: masks, run: fn(masks, x) {
            let mask =
              list.fold(variant, 0, fn(mask, p) {
                int.bitwise_or(
                  mask,
                  int.bitwise_shift_left(1, { y + p.1 } * width + x + p.0),
                )
              })
            [mask, ..masks]
          })
        })
    }
  })
  |> list.unique
}

fn first_free(blocked: Int, cell: Int, size: Int) -> Int {
  case
    cell >= size
    || int.bitwise_and(blocked, int.bitwise_shift_left(1, cell)) == 0
  {
    True -> cell
    False -> first_free(blocked, cell + 1, size)
  }
}

fn pack(
  by_cell: Dict(Int, List(Placement)),
  size: Int,
  blocked: Int,
  counts: List(Int),
  slack: Int,
  failed: Failed,
) -> #(Bool, Failed) {
  let key = #(blocked, counts)
  case list.all(counts, fn(n) { n == 0 }) {
    True -> #(True, failed)
    False ->
      case set.contains(failed, key) {
        True -> #(False, failed)
        False -> {
          let cell = first_free(blocked, 0, size)
          case cell == size {
            True -> #(False, set.insert(failed, key))
            False -> {
              let options = dict.get(by_cell, cell) |> result.unwrap([])
              let attempt =
                list.fold(options, #(False, failed), fn(acc, option) {
                  let count =
                    counts
                    |> list.drop(option.shape)
                    |> list.first
                    |> result.unwrap(0)
                  case
                    acc.0
                    || count == 0
                    || int.bitwise_and(blocked, option.mask) != 0
                  {
                    True -> acc
                    False -> {
                      let next =
                        list.index_map(counts, fn(n, i) {
                          case i == option.shape {
                            True -> n - 1
                            False -> n
                          }
                        })
                      pack(
                        by_cell,
                        size,
                        int.bitwise_or(blocked, option.mask),
                        next,
                        slack,
                        acc.1,
                      )
                    }
                  }
                })
              let attempt = case !attempt.0 && slack > 0 {
                True ->
                  pack(
                    by_cell,
                    size,
                    int.bitwise_or(blocked, int.bitwise_shift_left(1, cell)),
                    counts,
                    slack - 1,
                    attempt.1,
                  )
                False -> attempt
              }
              case attempt.0 {
                True -> attempt
                False -> #(False, set.insert(attempt.1, key))
              }
            }
          }
        }
      }
  }
}

fn fits(
  shapes: List(List(Point)),
  width: Int,
  height: Int,
  counts: List(Int),
) -> Bool {
  let assert True =
    width > 0 && height > 0 && list.length(shapes) == list.length(counts)
  let assert True = list.all(counts, fn(n) { n >= 0 })
  // Keep the search frontier on the shorter side.
  let #(width, height) = #(int.min(width, height), int.max(width, height))
  let size = width * height
  let area =
    list.zip(shapes, counts)
    |> list.map(fn(p) { list.length(p.0) * p.1 })
    |> int.sum
  let side =
    list.flatten(shapes)
    |> list.fold(1, fn(n, p) { int.max(n, int.max(p.0, p.1) + 1) })
  case area > size {
    True -> False
    False ->
      case int.sum(counts) <= { width / side } * { height / side } {
        True -> True
        False -> {
          let #(by_cell, possible) =
            list.zip(shapes, counts)
            |> list.index_fold(#(dict.new(), True), fn(acc, entry, index) {
              case entry.1 == 0 {
                True -> acc
                False -> {
                  let masks = placements(entry.0, width, height)
                  let table =
                    list.fold(masks, acc.0, fn(table, mask) {
                      int.range(0, size, with: table, run: fn(table, cell) {
                        case
                          int.bitwise_and(mask, int.bitwise_shift_left(1, cell))
                          == 0
                        {
                          True -> table
                          False -> {
                            let previous =
                              dict.get(table, cell) |> result.unwrap([])
                            dict.insert(table, cell, [
                              Placement(index, mask),
                              ..previous
                            ])
                          }
                        }
                      })
                    })
                  #(table, acc.1 && masks != [])
                }
              }
            })
          possible && pack(by_cell, size, 0, counts, size - area, set.new()).0
        }
      }
  }
}

fn number(source: String) -> Int {
  let assert Ok(n) = int.parse(source)
  let assert True = n >= 0
  n
}

fn solve(source: String) -> Int {
  let #(shapes, regions) =
    source
    |> string.replace("\r", "")
    |> string.trim
    |> string.split("\n\n")
    |> list.filter(fn(block) { string.trim(block) != "" })
    |> list.fold(#([], []), fn(acc, block) {
      let assert [header, ..rows] = string.split(block, "\n")
      case string.ends_with(header, ":") && !string.contains(header, "x") {
        True -> {
          let index = header |> string.drop_end(1) |> number
          let assert True = index == list.length(acc.0) && rows != []
          let assert Ok(first) = list.first(rows)
          let assert True =
            list.all(rows, fn(row) {
              string.length(row) == string.length(first)
              && list.all(string.to_graphemes(row), fn(c) {
                c == "." || c == "#"
              })
            })
          let cells =
            list.index_map(rows, fn(row, y) {
              row
              |> string.to_graphemes
              |> list.index_map(fn(c, x) { #(c, x) })
              |> list.filter_map(fn(p) {
                case p.0 {
                  "#" -> Ok(#(p.1, y))
                  _ -> Error(Nil)
                }
              })
            })
            |> list.flatten
          let assert True = cells != []
          #(list.append(acc.0, [normalise(cells)]), acc.1)
        }
        False -> #(acc.0, list.append(acc.1, [header, ..rows]))
      }
    })
  let assert True = shapes != []
  regions
  |> list.filter(fn(line) {
    let assert [dimensions, values] = string.split(string.trim(line), ":")
    let assert [w, h] = string.split(dimensions, "x")
    let counts =
      values
      |> string.split(" ")
      |> list.filter(fn(s) { s != "" })
      |> list.map(number)
    fits(shapes, number(w), number(h), counts)
  })
  |> list.length
}

pub fn main() {
  let cup = [#(0, 0), #(1, 0), #(2, 0), #(0, 1), #(0, 2), #(1, 2), #(2, 2)]
  let assert True = fits([cup], 4, 4, [2])
  let assert False = fits([cup], 3, 5, [2])
  let assert True = fits([[#(0, 0), #(1, 0), #(2, 0)]], 1, 3, [1])
  let assert 8 =
    orientations([#(0, 0), #(0, 1), #(0, 2), #(1, 2)]) |> list.length
  let assert 1 = solve("0:\n##\n\n2x2: 2\n1x3: 2\n")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
