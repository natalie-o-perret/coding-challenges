import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

fn range(lo: Int, hi: Int) -> List(Int) {
  int.range(lo, hi + 1, [], fn(a, x) { [x, ..a] }) |> list.reverse
}

fn bit(mask: Int, i: Int) -> Int {
  int.bitwise_and(int.bitwise_shift_right(mask, i), 1)
}

fn get(levels: Dict(Int, Int), l: Int) -> Int {
  case dict.get(levels, l) {
    Ok(m) -> m
    Error(_) -> 0
  }
}

fn parse(text: String) -> Int {
  let rows = string.split(string.trim(text), "\n") |> list.map(string.trim)
  let assert 5 = list.length(rows)
  list.index_fold(rows, 0, fn(mask, row, y) {
    let cells = string.to_graphemes(row)
    let assert 5 = list.length(cells)
    list.index_fold(cells, mask, fn(m, c, x) {
      case c {
        "." -> m
        "#" -> int.bitwise_or(m, int.bitwise_shift_left(1, 5 * y + x))
        _ -> panic as "Invalid bug grid"
      }
    })
  })
}

fn neighbours(i: Int, recursive: Bool) -> List(#(Int, Int)) {
  let x = i % 5
  let y = i / 5
  list.flat_map([#(1, 0), #(-1, 0), #(0, 1), #(0, -1)], fn(d) {
    let #(dx, dy) = d
    let nx = x + dx
    let ny = y + dy
    case recursive && nx == 2 && ny == 2 {
      True ->
        list.map(range(0, 4), fn(k) {
          #(1, case dx, dy {
            1, _ -> k * 5
            -1, _ -> k * 5 + 4
            _, 1 -> k
            _, _ -> 20 + k
          })
        })
      False ->
        case recursive && { nx < 0 || nx > 4 || ny < 0 || ny > 4 } {
          True -> [
            #(-1, case nx, ny {
              x, _ if x < 0 -> 11
              x, _ if x > 4 -> 13
              _, y if y < 0 -> 7
              _, _ -> 17
            }),
          ]
          False ->
            case nx >= 0 && nx < 5 && ny >= 0 && ny < 5 {
              True -> [#(0, ny * 5 + nx)]
              False -> []
            }
        }
    }
  })
}

fn step(levels: Dict(Int, Int), recursive: Bool) -> Dict(Int, Int) {
  let keys = [0, ..dict.keys(levels)]
  let lo = list.fold(keys, 0, int.min)
  let hi = list.fold(keys, 0, int.max)
  let extra = case recursive {
    True -> 1
    False -> 0
  }
  list.fold(range(lo - extra, hi + extra), dict.new(), fn(out, l) {
    let mask =
      list.fold(range(0, 24), 0, fn(mask, i) {
        case recursive && i == 12 {
          True -> mask
          False -> {
            let n =
              list.fold(neighbours(i, recursive), 0, fn(n, p) {
                n + bit(get(levels, l + p.0), p.1)
              })
            case n == 1 || n == 2 && bit(get(levels, l), i) == 0 {
              True -> int.bitwise_or(mask, int.bitwise_shift_left(1, i))
              False -> mask
            }
          }
        }
      })
    case mask {
      0 -> out
      _ -> dict.insert(out, l, mask)
    }
  })
}

fn repeat(mask: Int, seen: Dict(Int, Nil)) -> Int {
  case dict.has_key(seen, mask) {
    True -> mask
    False ->
      repeat(
        get(step(dict.from_list([#(0, mask)]), False), 0),
        dict.insert(seen, mask, Nil),
      )
  }
}

fn evolve(levels: Dict(Int, Int), minutes: Int) -> Dict(Int, Int) {
  case minutes {
    0 -> levels
    _ -> evolve(step(levels, True), minutes - 1)
  }
}

pub fn solve(text: String, recursive: Bool, minutes: Int) -> Int {
  let mask = parse(text)
  case recursive {
    False -> repeat(mask, dict.new())
    True ->
      evolve(
        dict.from_list([#(0, int.bitwise_and(mask, int.bitwise_not(4096)))]),
        minutes,
      )
      |> dict.values
      |> list.fold(0, fn(n, m) {
        n + list.fold(range(0, 24), 0, fn(n, i) { n + bit(m, i) })
      })
  }
}

pub fn checks() {
  let sample = "....#\n#..#.\n#..##\n..#..\n#...."
  let assert 2_129_920 = solve(sample, False, 200)
  let assert 99 = solve(sample, True, 10)
  let assert 0 = solve(".....\n.....\n..#..\n.....\n.....", True, 0)
}

pub fn answer(text: String, part2: Bool) -> Int {
  solve(text, part2, 200)
}
