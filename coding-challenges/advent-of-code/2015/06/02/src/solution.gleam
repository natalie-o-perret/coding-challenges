import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

type Operation {
  On
  Off
  Toggle
}

type Instruction {
  Instruction(operation: Operation, x1: Int, y1: Int, x2: Int, y2: Int)
}

type Span {
  Span(start: Int, end: Int, value: Int)
}

fn coordinate(source: String) -> #(Int, Int) {
  let assert [x, y] = string.split(source, ",") as "Invalid coordinate"
  #(number(x), number(y))
}

fn number(source: String) -> Int {
  let assert True =
    source != ""
    && list.all(string.to_utf_codepoints(source), fn(c) {
      let c = string.utf_codepoint_to_int(c)
      c >= 48 && c <= 57
    })
    as "Invalid coordinate"
  let assert Ok(value) = int.parse(source) as "Invalid coordinate"
  let assert True = value >= 0 && value < 1000 as "Coordinate out of bounds"
  value
}

fn parse(line: String) -> Instruction {
  let words =
    line
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(word) { word != "" })
  let #(operation, start, end) = case words {
    ["turn", "on", start, "through", end] -> #(On, start, end)
    ["turn", "off", start, "through", end] -> #(Off, start, end)
    ["toggle", start, "through", end] -> #(Toggle, start, end)
    _ -> panic as "Invalid instruction"
  }
  let #(x1, y1) = coordinate(start)
  let #(x2, y2) = coordinate(end)
  let assert True = x1 <= x2 && y1 <= y2 as "Reversed rectangle"
  Instruction(operation, x1, y1, x2, y2)
}

fn update(span: Span, instruction: Instruction) -> List(Span) {
  case span.end < instruction.x1 || span.start > instruction.x2 {
    True -> [span]
    False -> {
      let start = int.max(span.start, instruction.x1)
      let end = int.min(span.end, instruction.x2)
      let value = case instruction.operation {
        On -> span.value + 1
        Off -> int.max(0, span.value - 1)
        Toggle -> span.value + 2
      }
      let changed = Span(start, end, value)
      let tail = case end < span.end {
        True -> [changed, Span(end + 1, span.end, span.value)]
        False -> [changed]
      }
      case span.start < start {
        True -> [Span(span.start, start - 1, span.value), ..tail]
        False -> tail
      }
    }
  }
}

fn solve(source: String) -> Int {
  let instructions =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(line) { line != "" })
    |> list.map(parse)
  let rows =
    list.fold(
      instructions,
      list.repeat([Span(0, 999, 0)], 1000),
      fn(rows, instruction) {
        list.index_map(rows, fn(row, y) {
          case y >= instruction.y1 && y <= instruction.y2 {
            True -> list.flat_map(row, fn(span) { update(span, instruction) })
            False -> row
          }
        })
      },
    )
  list.fold(rows, 0, fn(total, row) {
    list.fold(row, total, fn(total, span) {
      total + { span.end - span.start + 1 } * span.value
    })
  })
}

pub fn main() {
  let assert 1 = solve("turn on 0,0 through 0,0")
  let assert 2_000_000 = solve("toggle 0,0 through 999,999")
  let assert 0 = solve("turn off 0,0 through 999,999")
  let assert 0 =
    solve(
      "turn on 999,999 through 999,999\nturn off 999,999 through 999,999\nturn off 999,999 through 999,999",
    )
  let assert 0 = solve("")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
