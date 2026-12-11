import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}
import gleam/string

type Branch {
  Branch(write: Bool, direction: Int, next: String)
}

fn at(values: List(a), index: Int) -> a {
  let assert Ok(value) = values |> list.drop(index) |> list.first
  value
}

fn field(line: String, prefix: String, suffix: String) -> String {
  let assert True =
    string.starts_with(line, prefix) && string.ends_with(line, suffix)
    as "Invalid blueprint"
  line
  |> string.drop_start(string.length(prefix))
  |> string.drop_end(string.length(suffix))
}

fn branch(rows: List(String), value: Int) -> Branch {
  let assert True =
    at(rows, 0) == "If the current value is " <> int.to_string(value) <> ":"
  let write = field(at(rows, 1), "- Write the value ", ".")
  let assert True = write == "0" || write == "1"
  let move = field(at(rows, 2), "- Move one slot to the ", ".")
  let direction = case move {
    "left" -> -1
    "right" -> 1
    _ -> panic as "Invalid move"
  }
  Branch(
    write == "1",
    direction,
    field(at(rows, 3), "- Continue with state ", "."),
  )
}

fn parse_blocks(
  rows: List(String),
  rules: Dict(String, #(Branch, Branch)),
) -> Dict(String, #(Branch, Branch)) {
  case rows {
    [] -> rules
    [header, ..rest] -> {
      let name = field(header, "In state ", ":")
      let assert True = name != "" && !dict.has_key(rules, name)
        as "Duplicate or empty state"
      let zero = branch(list.take(rest, 4), 0)
      let one = branch(rest |> list.drop(4) |> list.take(4), 1)
      parse_blocks(list.drop(rest, 8), dict.insert(rules, name, #(zero, one)))
    }
  }
}

fn execute(
  rules: Dict(String, #(Branch, Branch)),
  state: String,
  remaining: Int,
  tape: Set(Int),
  position: Int,
) -> Int {
  case remaining {
    0 -> set.size(tape)
    _ -> {
      let assert Ok(pair) = dict.get(rules, state)
      let b = case set.contains(tape, position) {
        True -> pair.1
        False -> pair.0
      }
      let tape = case b.write {
        True -> set.insert(tape, position)
        False -> set.delete(tape, position)
      }
      execute(rules, b.next, remaining - 1, tape, position + b.direction)
    }
  }
}

fn checksum(source: String) -> Int {
  let rows =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
  let assert [start, count, ..blocks] = rows
  let assert True = list.length(blocks) % 9 == 0
  let state = field(start, "Begin in state ", ".")
  let assert Ok(steps) =
    int.parse(field(count, "Perform a diagnostic checksum after ", " steps."))
  let assert True = steps >= 0
  let rules = parse_blocks(blocks, dict.new())
  let assert True =
    dict.has_key(rules, state)
    && list.all(dict.values(rules), fn(pair) {
      dict.has_key(rules, pair.0.next) && dict.has_key(rules, pair.1.next)
    })
    as "Undefined state"
  execute(rules, state, steps, set.new(), 0)
}

pub fn main() {
  let assert 2 =
    checksum(
      "Begin in state A.\nPerform a diagnostic checksum after 2 steps.\nIn state A:\nIf the current value is 0:\n- Write the value 1.\n- Move one slot to the right.\n- Continue with state A.\nIf the current value is 1:\n- Write the value 0.\n- Move one slot to the left.\n- Continue with state A.",
    )
  io.println("Gleam: " <> int.to_string(checksum(aoc.read_input())))
}
