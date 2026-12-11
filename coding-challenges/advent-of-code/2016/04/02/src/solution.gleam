import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/order
import gleam/result
import gleam/string

fn at(items: List(a), index: Int) -> a {
  case items, index {
    [v, ..], 0 -> v
    [_, ..rest], n if n > 0 -> at(rest, n - 1)
    _, _ -> panic as "index out of bounds"
  }
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  let assert True = n >= 0
  n
}

fn modulo(a: Int, b: Int) -> Int {
  let assert Ok(n) = int.modulo(a, b)
  n
}

fn solve(source: String, part: Int) -> String {
  let #(total, found) =
    source
    |> string.trim
    |> string.split("\n")
    |> list.fold(#(0, option.None), fn(state, raw) {
      let #(total, found) = state
      let assert [body, ending] = string.split(string.trim(raw), "[")
      let assert True = string.ends_with(ending, "]")
      let checksum = string.drop_end(ending, 1)
      let chunks = string.split(body, "-") |> list.reverse
      let assert [sector, ..names] = chunks
      let sector = number(sector)
      let name = names |> list.reverse |> string.join("-")
      let letters =
        name |> string.to_graphemes |> list.filter(fn(c) { c != "-" })
      let assert True =
        list.all(letters, fn(c) {
          string.contains("abcdefghijklmnopqrstuvwxyz", c)
        })
      let counts =
        list.fold(letters, dict.new(), fn(d, c) {
          dict.insert(
            d,
            c,
            dict.get(d, c) |> result.unwrap(0) |> fn(n) { n + 1 },
          )
        })
      let expected =
        counts
        |> dict.to_list
        |> list.sort(fn(a, b) {
          case int.compare(b.1, a.1) {
            order.Eq -> string.compare(a.0, b.0)
            other -> other
          }
        })
        |> list.take(5)
        |> list.map(fn(p) { p.0 })
        |> string.join("")
      case expected == checksum {
        False -> state
        True -> {
          let decoded =
            name
            |> string.to_graphemes
            |> list.map(fn(c) {
              case c {
                "-" -> " "
                _ -> {
                  let assert [n] = string.to_utf_codepoints(c)
                  let assert Ok(letter) =
                    string.utf_codepoint(
                      modulo(
                        string.utf_codepoint_to_int(n) - 97 + modulo(sector, 26),
                        26,
                      )
                      + 97,
                    )
                  string.from_utf_codepoints([letter])
                }
              }
            })
            |> string.join("")
          #(total + sector, case decoded {
            "northpole object storage" -> option.Some(sector)
            _ -> found
          })
        }
      }
    })
  int.to_string(case part {
    1 -> total
    _ -> {
      let assert option.Some(n) = found
      n
    }
  })
}

pub fn main() {
  let assert True =
    solve(
      "aaaaa-bbb-z-y-x-123[abxyz]\na-b-c-d-e-f-g-h-987[abcde]\nnot-a-real-room-404[oarel]\ntotally-real-room-200[decoy]\nmnqsgonkd-naidbs-rsnqzfd-1[ndsqa]",
      2,
    )
    == at(["1515", "1"], 2 - 1)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
