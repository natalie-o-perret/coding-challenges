import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

@external(erlang, "file", "get_cwd")
fn cwd() -> Result(List(Int), Nil)

fn parse_words(words, previous, floor, items) {
  case words {
    [] -> items
    [raw, ..rest] -> {
      let word = raw |> string.replace(",", "") |> string.replace(".", "")
      let items = case word {
        "generator" | "microchip" -> {
          let k = case word {
            "generator" -> 0
            _ -> 1
          }
          let name = case k {
            0 -> previous
            _ -> {
              let assert True = string.ends_with(previous, "-compatible")
              string.drop_end(previous, 11)
            }
          }
          let assert True = name != ""
          let assert False = dict.has_key(items, #(name, k))
          dict.insert(items, #(name, k), floor)
        }
        _ -> items
      }
      parse_words(rest, word, floor, items)
    }
  }
}

fn safe(pairs) {
  list.all(pairs, fn(p) {
    p / 4 == p % 4 || !list.any(pairs, fn(q) { q / 4 == p % 4 })
  })
}

fn neighbours(e, pairs) {
  let items =
    pairs
    |> list.index_map(fn(p, i) {
      list.filter([2 * i, 2 * i + 1], fn(item) {
        case item % 2 {
          0 -> p / 4 == e
          _ -> p % 4 == e
        }
      })
    })
    |> list.flatten
  let cargo =
    items
    |> list.index_map(fn(a, i) {
      list.drop(items, i) |> list.map(fn(b) { #(a, b) })
    })
    |> list.flatten
  [e - 1, e + 1]
  |> list.filter(fn(dest) {
    dest >= 0
    && dest < 4
    && { dest > e || list.any(pairs, fn(p) { p / 4 < e || p % 4 < e }) }
  })
  |> list.flat_map(fn(dest) {
    cargo
    |> list.filter_map(fn(cargo) {
      let #(a, b) = cargo
      let moved =
        pairs
        |> list.index_map(fn(p, i) {
          let delta =
            list.filter([2 * i, 2 * i + 1], fn(item) { item == a || item == b })
            |> list.fold(0, fn(delta, item) {
              delta
              + case item % 2 {
                0 -> 4
                _ -> 1
              }
            })
          p + { dest - e } * delta
        })
      case safe(moved) {
        True -> Ok(#(dest, list.sort(moved, int.compare)))
        False -> Error(Nil)
      }
    })
  })
}

fn bfs(front, back, seen) {
  case front {
    [] -> {
      let assert False = list.is_empty(back)
      bfs(list.reverse(back), [], seen)
    }
    [#(e, pairs, distance), ..rest] ->
      case list.all(pairs, fn(p) { p == 15 }) {
        True -> distance
        False -> {
          let #(back, seen) =
            neighbours(e, pairs)
            |> list.fold(#(back, seen), fn(state, next) {
              let #(back, seen) = state
              case dict.has_key(seen, next) {
                True -> state
                False -> #(
                  [#(next.0, next.1, distance + 1), ..back],
                  dict.insert(seen, next, Nil),
                )
              }
            })
          bfs(rest, back, seen)
        }
      }
  }
}

fn solve(text: String, extra: Bool) -> Int {
  let lines = string.split(string.trim(text), "\n")
  let assert 4 = list.length(lines)
  let names = ["first", "second", "third", "fourth"]
  let items =
    list.index_map(lines, fn(line, floor) {
      let assert Ok(name) = list.first(list.drop(names, floor))
      let assert True =
        string.starts_with(line, "The " <> name <> " floor contains ")
      #(floor, line)
    })
    |> list.fold(dict.new(), fn(items, line) {
      parse_words(string.split(line.1, " "), "", line.0, items)
    })
  let names = dict.keys(items) |> list.map(fn(key) { key.0 }) |> list.unique
  let assert False = list.is_empty(names)
  let pairs =
    list.map(names, fn(name) {
      let assert Ok(g) = dict.get(items, #(name, 0))
      let assert Ok(m) = dict.get(items, #(name, 1))
      4 * g + m
    })
  let pairs =
    case extra {
      True -> [0, 0, ..pairs]
      False -> pairs
    }
    |> list.sort(int.compare)
  let assert True = safe(pairs)
  bfs([#(0, pairs, 0)], [], dict.from_list([#(#(0, pairs), Nil)]))
}

pub fn main() {
  let sample =
    "The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.\nThe second floor contains a hydrogen generator.\nThe third floor contains a lithium generator.\nThe fourth floor contains nothing relevant."
  let assert 11 = solve(sample, False)
  let assert Ok(path) = cwd()
  let extra = case list.reverse(path) {
    [50, 48, 47, ..] -> True
    _ -> False
  }
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), extra)))
}
