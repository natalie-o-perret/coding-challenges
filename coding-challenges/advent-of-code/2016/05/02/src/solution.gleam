import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn at(items: List(a), index: Int) -> a {
  case items, index {
    [v, ..], 0 -> v
    [_, ..rest], n if n > 0 -> at(rest, n - 1)
    _, _ -> panic as "index out of bounds"
  }
}

fn mine(
  door: String,
  part: Int,
  zeros: Int,
  size: Int,
  index: Int,
  output: List(String),
  filled: Int,
) -> String {
  case filled == size {
    True -> string.join(output, "")
    False -> {
      let candidate = door <> int.to_string(index)
      let bits = zeros * 4
      let valid = case aoc.md5_bytes(candidate) {
        <<0:size(bits), _:bits>> -> True
        _ -> False
      }
      case valid {
        False -> mine(door, part, zeros, size, index + 1, output, filled)
        True -> {
          let hash = aoc.md5(candidate)
          let p = case part {
            1 -> Ok(filled)
            _ -> int.parse(string.slice(hash, zeros, 1))
          }
          case p {
            Ok(p) if p >= 0 && p < size ->
              case at(output, p) {
                "" -> {
                  let c =
                    string.slice(
                      hash,
                      case part {
                        1 -> zeros
                        _ -> zeros + 1
                      },
                      1,
                    )
                  mine(
                    door,
                    part,
                    zeros,
                    size,
                    index + 1,
                    list.index_map(output, fn(old, i) {
                      case i == p {
                        True -> c
                        False -> old
                      }
                    }),
                    filled + 1,
                  )
                }
                _ -> mine(door, part, zeros, size, index + 1, output, filled)
              }
            _ -> mine(door, part, zeros, size, index + 1, output, filled)
          }
        }
      }
    }
  }
}

fn password(door: String, part: Int, zeros: Int, size: Int) -> String {
  mine(door, part, zeros, size, 0, list.repeat("", size), 0)
}

fn solve(source: String, part: Int) -> String {
  let door = string.trim(source)
  let assert True =
    door != ""
    && !string.contains(door, " ")
    && !string.contains(door, "\n")
    && !string.contains(door, "\t")
  password(door, part, 5, 8)
}

pub fn main() {
  let assert "89" = password("abc", 1, 1, 2)
  let assert "30" = password("abc", 2, 1, 2)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
