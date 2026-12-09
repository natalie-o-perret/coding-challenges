import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Frame {
  Frame(children: Int, metadata: Int, values: Dict(Int, Int), count: Int)
}

fn integers(tokens: List(String), acc: List(Int)) -> Result(List(Int), Nil) {
  case tokens {
    [] -> Ok(list.reverse(acc))
    [token, ..rest] -> {
      let valid =
        string.to_utf_codepoints(token)
        |> list.all(fn(c) {
          let n = string.utf_codepoint_to_int(c)
          n >= 48 && n <= 57
        })
      case valid, int.parse(token) {
        True, Ok(n) -> integers(rest, [n, ..acc])
        _, _ -> Error(Nil)
      }
    }
  }
}

fn metadata(
  data: List(Int),
  count: Int,
  values: Dict(Int, Int),
  children: Int,
  total: Int,
  value: Int,
) -> Result(#(List(Int), Int, Int), Nil) {
  case count, data {
    0, _ -> Ok(#(data, total, value))
    _, [n, ..rest] -> {
      let add = case children {
        0 -> n
        _ -> dict.get(values, n) |> result.unwrap(0)
      }
      metadata(rest, count - 1, values, children, total + n, value + add)
    }
    _, [] -> Error(Nil)
  }
}

fn scan(
  data: List(Int),
  stack: List(Frame),
  total: Int,
  value: Int,
) -> Result(#(Int, Int), Nil) {
  case stack, data {
    [], [] -> Ok(#(total, value))
    [], _ -> Error(Nil)
    [Frame(children, n, values, count), ..parents], _ if children > 0 -> {
      case data {
        [c, m, ..rest] ->
          scan(
            rest,
            [
              Frame(c, m, dict.new(), 0),
              Frame(children - 1, n, values, count),
              ..parents
            ],
            total,
            value,
          )
        _ -> Error(Nil)
      }
    }
    [Frame(_, n, values, count), ..parents], _ -> {
      use parsed <- result.try(metadata(data, n, values, count, total, 0))
      let #(rest, total, value) = parsed
      let parents = case parents {
        [] -> []
        [Frame(c, m, vs, size), ..tail] -> [
          Frame(c, m, dict.insert(vs, size + 1, value), size + 1),
          ..tail
        ]
      }
      scan(rest, parents, total, value)
    }
  }
}

pub fn solve(source: String) -> Result(#(Int, Int), Nil) {
  let tokens =
    source
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(t) { t != "" })
  use data <- result.try(integers(tokens, []))
  case data {
    [c, m, ..rest] -> scan(rest, [Frame(c, m, dict.new(), 0)], 0, 0)
    _ -> Error(Nil)
  }
}

pub fn checks() {
  let assert Ok(#(138, 66)) = solve("2 3 0 3 10 11 12 1 1 0 1 99 2 1 1 2")
  let assert Ok(#(10, 7)) = solve("1 3 0 1 7 0 1 2")
  list.each(["", "0", "0 1", "0 0 1", "-1 0", "0 -1"], fn(s) {
    let assert Error(Nil) = solve(s)
  })
}
