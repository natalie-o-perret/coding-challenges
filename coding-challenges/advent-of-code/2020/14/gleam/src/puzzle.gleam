import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

fn natural(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      string.contains("0123456789", c)
    })
  let assert Ok(n) = int.parse(s)
  let assert True = n < 68_719_476_736
  n
}

fn mask_bits(mask: String) -> #(Int, Int, Int) {
  let chars = string.to_graphemes(mask)
  let assert True =
    list.length(chars) == 36
    && list.all(chars, fn(c) { list.contains(["X", "0", "1"], c) })
  list.fold(chars, #(0, 0, 0), fn(state, c) {
    let #(ones, fixed, keep) = state
    #(
      ones
        * 2
        + case c {
        "1" -> 1
        _ -> 0
      },
      fixed
        * 2
        + case c {
        "X" -> 0
        _ -> 1
      },
      keep
        * 2
        + case c {
        "0" -> 0
        _ -> 1
      },
    )
  })
}

fn popcount(n: Int, count: Int) -> Int {
  case n {
    0 -> count
    _ -> popcount(n / 2, count + n % 2)
  }
}

fn volume(fixed: Int) -> Int {
  int.bitwise_shift_left(1, 36 - popcount(fixed, 0))
}

fn add(
  m: Dict(#(Int, Int), Int),
  key: #(Int, Int),
  value: Int,
) -> Dict(#(Int, Int), Int) {
  let n = result.unwrap(dict.get(m, key), 0) + value
  case n {
    0 -> dict.delete(m, key)
    _ -> dict.insert(m, key, n)
  }
}

pub fn solve(source: String, part: Int) -> Int {
  let #(mask, memory, writes) =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.fold(#("", dict.new(), []), fn(state, line) {
      let #(mask, memory, writes) = state
      let assert [left, right] = string.split(line, " = ")
      case left {
        "mask" -> {
          let _ = mask_bits(right)
          #(right, memory, writes)
        }
        _ -> {
          let assert True =
            mask != ""
            && string.starts_with(left, "mem[")
            && string.ends_with(left, "]")
          let address = natural(string.slice(left, 4, string.length(left) - 5))
          let value = natural(right)
          let #(ones, fixed, keep) = mask_bits(mask)
          case part {
            1 -> #(
              mask,
              dict.insert(
                memory,
                address,
                int.bitwise_or(int.bitwise_and(value, keep), ones),
              ),
              writes,
            )
            _ -> #(mask, memory, [
              #(
                fixed,
                int.bitwise_and(int.bitwise_or(address, ones), fixed),
                value,
              ),
              ..writes
            ])
          }
        }
      }
    })
  let assert True = mask != ""
  case part {
    1 -> list.fold(dict.values(memory), 0, fn(a, b) { a + b })
    _ -> {
      let #(total, _) =
        list.fold(writes, #(0, dict.new()), fn(state, write) {
          let #(total, covered) = state
          let #(fixed, bits, value) = write
          let #(size, updates) =
            list.fold(
              dict.to_list(covered),
              #(volume(fixed), dict.from_list([#(#(fixed, bits), 1)])),
              fn(state, entry) {
                let #(size, updates) = state
                let #(#(f, b), sign) = entry
                let conflict =
                  int.bitwise_and(
                    int.bitwise_and(int.bitwise_exclusive_or(bits, b), fixed),
                    f,
                  )
                case conflict == 0 {
                  False -> #(size, updates)
                  True -> {
                    let cube = #(
                      int.bitwise_or(fixed, f),
                      int.bitwise_or(bits, b),
                    )
                    #(
                      size - sign * volume(cube.0),
                      add(updates, cube, 0 - sign),
                    )
                  }
                }
              },
            )
          let covered =
            list.fold(dict.to_list(updates), covered, fn(m, entry) {
              add(m, entry.0, entry.1)
            })
          #(total + value * size, covered)
        })
      total
    }
  }
}

pub fn check() {
  let assert 165 =
    solve(
      "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXX1XXXX0X\nmem[8] = 11\nmem[7] = 101\nmem[8] = 0",
      1,
    )
  let assert 208 =
    solve(
      "mask = 000000000000000000000000000000X1001X\nmem[42] = 100\nmask = 00000000000000000000000000000000X0XX\nmem[26] = 1",
      2,
    )
  let assert 137_438_953_472 =
    solve("mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX\nmem[0] = 2", 2)
}
