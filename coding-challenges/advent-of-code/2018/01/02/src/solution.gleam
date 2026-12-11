import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order
import gleam/set
import gleam/string

type Row =
  #(Int, Int, Int)

fn zero_repeat(values: List(Int), frequency: Int, seen: set.Set(Int)) -> Int {
  let assert [value, ..rest] = values
  let next = frequency + value
  case set.contains(seen, next) {
    True -> next
    False -> zero_repeat(rest, next, set.insert(seen, next))
  }
}

fn scan(
  rows: List(Row),
  previous: Option(Row),
  best: Option(#(Int, Int)),
  step: Int,
  size: Int,
  direction: Int,
) -> Option(Int) {
  case rows {
    [] -> option.map(best, fn(pair) { pair.1 })
    [#(residue, value, index) as row, ..rest] -> {
      case previous {
        Some(#(r, old, first)) if r == residue -> {
          let time = case old == value {
            True -> index
            False -> { value - old } / step * size + first
          }
          let best = case best {
            Some(#(t, _)) if t <= time -> best
            _ -> Some(#(time, value * direction))
          }
          let previous = case old == value {
            True -> previous
            False -> Some(row)
          }
          scan(rest, previous, best, step, size, direction)
        }
        _ -> scan(rest, Some(row), best, step, size, direction)
      }
    }
  }
}

pub fn solve(source: String) -> Option(Int) {
  let values =
    source
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
    |> list.map(fn(s) {
      let assert Ok(n) = int.parse(s)
      n
    })
  let assert False = list.is_empty(values)
  let #(total, prefixes) =
    list.map_fold(values, 0, fn(total, value) { #(total + value, total) })
  case total {
    0 -> Some(zero_repeat(values, 0, set.from_list([0])))
    _ -> {
      let direction = case total > 0 {
        True -> 1
        False -> -1
      }
      let step = int.absolute_value(total)
      // Only neighbouring prefix levels in a residue can give the earliest repeat.
      let rows =
        prefixes
        |> list.index_map(fn(p, i) {
          let v = p * direction
          #({ v % step + step } % step, v, i)
        })
        |> list.sort(fn(a, b) {
          case int.compare(a.0, b.0) {
            order.Eq ->
              case int.compare(a.1, b.1) {
                order.Eq -> int.compare(a.2, b.2)
                other -> other
              }
            other -> other
          }
        })
      scan(rows, None, None, step, list.length(values), direction)
    }
  }
}

pub fn main() {
  let assert Some(2) = solve("+1\n-2\n+3\n+1")
  let assert Some(10) = solve("+3\n+3\n+4\n-2\n-4")
  let assert Some(-10) = solve("-3\n-3\n-4\n+2\n+4")
  let assert Some(0) = solve("+1\n-1")
  let assert None = solve("+1")
  let assert Some(1_000_000_000) = solve("+1000000000\n-999999999")
  let assert Some(-1_000_000_000) = solve("-1000000000\n+999999999")
  let assert Some(answer) = solve(aoc.read_input())
  io.println("Gleam: " <> int.to_string(answer))
}
