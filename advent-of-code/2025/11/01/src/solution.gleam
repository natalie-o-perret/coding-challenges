import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

fn valid_name(name: String) -> Bool {
  name != ""
  && list.all(string.to_utf_codepoints(name), fn(c) {
    let c = string.utf_codepoint_to_int(c)
    c >= 97 && c <= 122
  })
}

fn paths(
  graph: Dict(String, List(String)),
  node: String,
  old_seen: Int,
  required: Bool,
  memo: Dict(#(String, Int), Int),
  visiting: List(#(String, Int)),
) -> #(Int, Dict(#(String, Int), Int)) {
  let seen =
    int.bitwise_or(old_seen, case node {
      "dac" -> 1
      "fft" -> 2
      _ -> 0
    })
  let state = #(node, seen)
  case node == "out" {
    True -> #(
      case !required || seen == 3 {
        True -> 1
        False -> 0
      },
      memo,
    )
    False ->
      case dict.get(memo, state) {
        Ok(total) -> #(total, memo)
        Error(_) -> {
          let assert False = list.contains(visiting, state)
          let children = dict.get(graph, node) |> result.unwrap([])
          let #(total, memo) =
            list.fold(children, #(0, memo), fn(acc, child) {
              let #(count, memo) =
                paths(graph, child, seen, required, acc.1, [state, ..visiting])
              #(acc.0 + count, memo)
            })
          #(total, dict.insert(memo, state, total))
        }
      }
  }
}

fn solve(source: String, required: Bool) -> Int {
  let graph =
    source
    |> string.split("\n")
    |> list.filter(fn(s) { string.trim(s) != "" })
    |> list.fold(dict.new(), fn(graph, raw) {
      let assert [name, outputs] = string.split(string.trim_end(raw), ":")
      let assert True = valid_name(name) && !dict.has_key(graph, name)
      let children =
        outputs |> string.split(" ") |> list.filter(fn(s) { s != "" })
      let assert True = list.all(children, valid_name)
      dict.insert(graph, name, children)
    })
  let start = case required {
    True -> "svr"
    False -> "you"
  }
  paths(graph, start, 0, required, dict.new(), []).0
}

pub fn main() {
  let assert 2 = solve("you: a b\na: out\nb: out\n", False)
  let assert 1 = solve("svr: dac\ndac: fft\nfft: out\n", True)
  let assert 1 = solve("svr: fft\nfft: dac\ndac: out\n", True)
  let assert 0 = solve("svr: fft\nfft: out\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
