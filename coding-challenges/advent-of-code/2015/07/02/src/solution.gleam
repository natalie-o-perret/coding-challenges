import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string

type Operand {
  Literal(Int)
  Wire(String)
}

type Operation {
  And
  Or
  LeftShift
  RightShift
}

type Expression {
  Assign(Operand)
  Not(Operand)
  Binary(Operand, Operation, Operand)
}

fn is_wire(source: String) -> Bool {
  source != ""
  && list.all(string.to_utf_codepoints(source), fn(c) {
    let c = string.utf_codepoint_to_int(c)
    c >= 97 && c <= 122
  })
}

fn operand(source: String) -> Operand {
  case is_wire(source) {
    True -> Wire(source)
    False -> {
      let assert True =
        source != ""
        && list.all(string.to_utf_codepoints(source), fn(c) {
          let c = string.utf_codepoint_to_int(c)
          c >= 48 && c <= 57
        })
        as "Invalid operand"
      let assert Ok(value) = int.parse(source) as "Invalid operand"
      let assert True = value >= 0 && value <= 65_535 as "Operand out of range"
      Literal(value)
    }
  }
}

fn parse(source: String) -> dict.Dict(String, Expression) {
  source
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.filter(fn(line) { line != "" })
  |> list.fold(dict.new(), fn(circuit, line) {
    let tokens =
      line
      |> string.replace("\t", " ")
      |> string.split(" ")
      |> list.filter(fn(token) { token != "" })
    let #(wire, expression) = case tokens {
      [value, "->", wire] -> #(wire, Assign(operand(value)))
      ["NOT", value, "->", wire] -> #(wire, Not(operand(value)))
      [left, operation, right, "->", wire] -> {
        let operation = case operation {
          "AND" -> And
          "OR" -> Or
          "LSHIFT" -> LeftShift
          "RSHIFT" -> RightShift
          _ -> panic as "Invalid operation"
        }
        #(wire, Binary(operand(left), operation, operand(right)))
      }
      _ -> panic as "Invalid instruction"
    }
    let assert True = is_wire(wire) as "Invalid wire"
    let assert False = dict.has_key(circuit, wire) as "Duplicate wire"
    dict.insert(circuit, wire, expression)
  })
}

fn resolve(
  item: Operand,
  circuit: dict.Dict(String, Expression),
  cache: dict.Dict(String, Int),
  visiting: set.Set(String),
) -> #(Int, dict.Dict(String, Int)) {
  case item {
    Literal(value) -> #(value, cache)
    Wire(wire) ->
      case dict.get(cache, wire) {
        Ok(value) -> #(value, cache)
        Error(_) -> {
          let assert False = set.contains(visiting, wire) as "Circuit cycle"
          let assert Ok(expression) = dict.get(circuit, wire) as "Missing wire"
          let visiting = set.insert(visiting, wire)
          let #(value, cache) = case expression {
            Assign(value) -> resolve(value, circuit, cache, visiting)
            Not(value) -> {
              let #(value, cache) = resolve(value, circuit, cache, visiting)
              #(int.bitwise_not(value), cache)
            }
            Binary(left, operation, right) -> {
              let #(left, cache) = resolve(left, circuit, cache, visiting)
              let #(right, cache) = resolve(right, circuit, cache, visiting)
              let value = case operation {
                And -> int.bitwise_and(left, right)
                Or -> int.bitwise_or(left, right)
                LeftShift ->
                  case right >= 16 {
                    True -> 0
                    False -> int.bitwise_shift_left(left, right)
                  }
                RightShift ->
                  case right >= 16 {
                    True -> 0
                    False -> int.bitwise_shift_right(left, right)
                  }
              }
              #(value, cache)
            }
          }
          let value = int.bitwise_and(value, 65_535)
          #(value, dict.insert(cache, wire, value))
        }
      }
  }
}

fn evaluate(circuit: dict.Dict(String, Expression)) -> dict.Dict(String, Int) {
  list.fold(dict.keys(circuit), dict.new(), fn(cache, wire) {
    let #(_, cache) = resolve(Wire(wire), circuit, cache, set.new())
    cache
  })
}

fn solve(source: String) -> Int {
  let circuit = parse(source)
  let assert Ok(first) = dict.get(evaluate(circuit), "a") as "Missing wire a"
  let circuit = dict.insert(circuit, "b", Assign(Literal(first)))
  let assert Ok(value) = dict.get(evaluate(circuit), "a") as "Missing wire a"
  value
}

pub fn main() {
  let sample =
    evaluate(parse(
      "123 -> x\n456 -> y\nx AND y -> d\nx OR y -> e\nx LSHIFT 2 -> f\ny RSHIFT 2 -> g\nNOT x -> h\nNOT y -> i",
    ))
  let assert [72, 507, 492, 114, 65_412, 65_079] =
    list.map(["d", "e", "f", "g", "h", "i"], fn(wire) {
      let assert Ok(value) = dict.get(sample, wire)
      value
    })
  let assert 4 = solve("b LSHIFT 1 -> a\n1 -> b")
  let assert 65_534 = solve("65535 LSHIFT 1 -> a")
  let assert 0 = solve("1 LSHIFT 16 -> a")
  let assert 0 = solve("NOT 65535 -> a")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
