import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Tile {
  Tile(id: Int, grid: List(List(String)))
}

type Variant {
  Variant(
    tile: Int,
    id: Int,
    grid: List(List(String)),
    top: String,
    bottom: String,
    left: String,
    right: String,
  )
}

fn at(items: List(a), index: Int) -> a {
  let assert Ok(value) = list.first(list.drop(items, index))
  value
}

fn indices(count: Int) -> List(Int) {
  case count <= 0 {
    True -> []
    False -> int.range(0, count, [], fn(acc, i) { [i, ..acc] }) |> list.reverse
  }
}

fn rotate(grid: List(List(String))) -> List(List(String)) {
  list.map(indices(list.length(at(grid, 0))), fn(x) {
    list.map(list.reverse(grid), fn(row) { at(row, x) })
  })
}

fn orientations(grid: List(List(String))) -> List(List(List(String))) {
  list.flat_map([grid, list.map(grid, list.reverse)], fn(image) {
    let one = rotate(image)
    let two = rotate(one)
    [image, one, two, rotate(two)]
  })
}

fn parse_tile(block: String) -> Tile {
  let assert [header, ..rows] = string.split(block, "\n")
  let assert True =
    string.starts_with(header, "Tile ") && string.ends_with(header, ":")
  let label = header |> string.drop_start(5) |> string.drop_end(1)
  let assert True =
    string.length(label) > 0
    && list.all(string.to_graphemes(label), fn(c) {
      list.contains(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
    })
  let assert Ok(id) = int.parse(label)
  let assert True = id > 0
  let size = list.length(rows)
  let assert True =
    size >= 3
    && list.all(rows, fn(row) {
      string.length(row) == size
      && list.all(string.to_graphemes(row), fn(c) { c == "." || c == "#" })
    })
  Tile(id, list.map(rows, string.to_graphemes))
}

fn square_width(count: Int, width: Int) -> Int {
  case width * width >= count {
    True -> {
      let assert True = width * width == count
      width
    }
    False -> square_width(count, width + 1)
  }
}

fn search(
  placed: List(Variant),
  used: Set(Int),
  total: Int,
  width: Int,
  all: List(Variant),
  by_top: Dict(String, List(Variant)),
  by_left: Dict(String, List(Variant)),
) -> Result(List(Variant), Nil) {
  let position = list.length(placed)
  case position == total {
    True -> Ok(list.reverse(placed))
    False -> {
      let top = case position >= width {
        True -> Some(at(placed, width - 1).bottom)
        False -> None
      }
      let left = case position % width != 0 {
        True -> Some(at(placed, 0).right)
        False -> None
      }
      let candidates = case left, top {
        Some(edge), _ -> dict.get(by_left, edge) |> result.unwrap([])
        _, Some(edge) -> dict.get(by_top, edge) |> result.unwrap([])
        _, _ -> all
      }
      try_tiles(
        candidates,
        top,
        placed,
        used,
        total,
        width,
        all,
        by_top,
        by_left,
      )
    }
  }
}

fn try_tiles(
  candidates: List(Variant),
  top: Option(String),
  placed: List(Variant),
  used: Set(Int),
  total: Int,
  width: Int,
  all: List(Variant),
  by_top: Dict(String, List(Variant)),
  by_left: Dict(String, List(Variant)),
) -> Result(List(Variant), Nil) {
  case candidates {
    [] -> Error(Nil)
    [v, ..rest] -> {
      let matches = case top {
        None -> True
        Some(edge) -> v.top == edge
      }
      case !set.contains(used, v.tile) && matches {
        True -> {
          case
            search(
              [v, ..placed],
              set.insert(used, v.tile),
              total,
              width,
              all,
              by_top,
              by_left,
            )
          {
            Ok(solution) -> Ok(solution)
            Error(_) ->
              try_tiles(
                rest,
                top,
                placed,
                used,
                total,
                width,
                all,
                by_top,
                by_left,
              )
          }
        }
        False ->
          try_tiles(rest, top, placed, used, total, width, all, by_top, by_left)
      }
    }
  }
}

fn arrange(source: String) -> #(List(Variant), Int) {
  let tiles =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim
    |> string.split("\n\n")
    |> list.map(parse_tile)
  let total = list.length(tiles)
  let size = list.length(at(tiles, 0).grid)
  let assert True = list.all(tiles, fn(tile) { list.length(tile.grid) == size })
  let assert True =
    list.length(list.unique(list.map(tiles, fn(tile) { tile.id }))) == total
  let width = square_width(total, 1)
  let variants =
    tiles
    |> list.index_map(fn(tile, index) {
      list.map(orientations(tile.grid), fn(image) {
        Variant(
          index,
          tile.id,
          image,
          string.join(at(image, 0), ""),
          string.join(at(image, size - 1), ""),
          string.join(list.map(image, fn(row) { at(row, 0) }), ""),
          string.join(list.map(image, fn(row) { at(row, size - 1) }), ""),
        )
      })
    })
    |> list.flatten
  let by_top = list.group(variants, fn(v) { v.top })
  let by_left = list.group(variants, fn(v) { v.left })
  let assert Ok(placed) =
    search([], set.new(), total, width, variants, by_top, by_left)
  #(placed, width)
}

fn monster() -> List(#(Int, Int)) {
  [
    #(0, 18),
    #(1, 0),
    #(1, 5),
    #(1, 6),
    #(1, 11),
    #(1, 12),
    #(1, 17),
    #(1, 18),
    #(1, 19),
    #(2, 1),
    #(2, 4),
    #(2, 7),
    #(2, 10),
    #(2, 13),
    #(2, 16),
  ]
}

fn hashes(image: List(List(String))) -> Set(#(Int, Int)) {
  list.index_fold(image, set.new(), fn(acc, row, y) {
    list.index_fold(row, acc, fn(acc, cell, x) {
      case cell {
        "#" -> set.insert(acc, #(y, x))
        _ -> acc
      }
    })
  })
}

fn monster_cells(image: List(List(String))) -> Set(#(Int, Int)) {
  let pixels = hashes(image)
  list.fold(indices(list.length(image) - 2), set.new(), fn(covered, y) {
    list.fold(indices(list.length(at(image, 0)) - 19), covered, fn(covered, x) {
      let cells =
        list.map(monster(), fn(offset) { #(y + offset.0, x + offset.1) })
      case list.all(cells, fn(cell) { set.contains(pixels, cell) }) {
        True -> list.fold(cells, covered, set.insert)
        False -> covered
      }
    })
  })
}

fn roughness(image: List(List(String))) -> Int {
  let maximum =
    list.fold(orientations(image), 0, fn(best, grid) {
      let count = set.size(monster_cells(grid))
      case count > best {
        True -> count
        False -> best
      }
    })
  set.size(hashes(image)) - maximum
}

pub fn solve(source: String, part: Int) -> Int {
  let #(placed, width) = arrange(source)
  case part {
    1 ->
      list.fold(
        [0, width - 1, list.length(placed) - width, list.length(placed) - 1],
        1,
        fn(product, index) { product * at(placed, index).id },
      )
    2 -> {
      let inner = list.length(at(placed, 0).grid) - 2
      let image =
        list.flat_map(indices(width), fn(row) {
          list.map(indices(inner), fn(y) {
            list.flat_map(indices(width), fn(column) {
              at(at(placed, row * width + column).grid, y + 1)
              |> list.drop(1)
              |> list.take(inner)
            })
          })
        })
      roughness(image)
    }
    _ -> panic as "Part must be 1 or 2"
  }
}

pub fn check() {
  let tiny =
    indices(4)
    |> list.map(fn(i) { "Tile " <> int.to_string(i + 1) <> ":\n...\n.#.\n..." })
    |> string.join("\n\n")
  let assert 24 = solve(tiny, 1)
  let assert 4 = solve(tiny, 2)
  let cells =
    list.fold([0, 1], set.new(), fn(acc, shift) {
      list.fold(monster(), acc, fn(acc, offset) {
        set.insert(acc, #(offset.0, offset.1 + shift))
      })
    })
  let image =
    list.map(indices(3), fn(y) {
      list.map(indices(21), fn(x) {
        case set.contains(cells, #(y, x)) {
          True -> "#"
          False -> "."
        }
      })
    })
  let assert True = monster_cells(image) == cells
  let assert 0 = roughness(image)
  let rectangle = list.map(["#..", ".##"], string.to_graphemes)
  let assert True = rotate(rotate(rotate(rotate(rectangle)))) == rectangle
}
