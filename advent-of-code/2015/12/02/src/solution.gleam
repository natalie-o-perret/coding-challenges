import aoc
import gleam/dict.{type Dict}
import gleam/dynamic/decode
import gleam/int
import gleam/io
import gleam/json
import gleam/list

type Value {
  Number(Int)
  Text(String)
  Array(List(Value))
  Object(Dict(String, Value))
  Other
}

fn value_decoder() -> decode.Decoder(Value) {
  use <- decode.recursive
  decode.one_of(decode.map(decode.int, Number), [
    decode.map(decode.string, Text),
    decode.map(decode.list(value_decoder()), Array),
    decode.map(decode.dict(decode.string, value_decoder()), Object),
    decode.map(decode.optional(decode.bool), fn(_) { Other }),
  ])
}

fn total(value: Value) -> Int {
  case value {
    Number(number) -> number
    Array(children) ->
      list.fold(children, 0, fn(sum, child) { sum + total(child) })
    Object(properties) -> {
      let children = dict.values(properties)
      case list.contains(children, Text("red")) {
        True -> 0
        False -> total(Array(children))
      }
    }
    _ -> 0
  }
}

fn solve(source: String) -> Int {
  let assert Ok(value) = json.parse(source, value_decoder())
    as "Expected valid JSON with integer numbers"
  total(value)
}

pub fn main() {
  let assert 8 = solve("{\"a\":[1,{\"b\":\"red\",\"c\":2},3],\"d\":4}")
  let assert 3 = solve("[-1,{\"2\":\"3\",\"x\":4},true,null]")
  let assert 6 = solve("[\"red\",1,5]")
  let assert 5 = solve("{\"red\":5,\"a\":\"6\"}")
  let assert 0 = solve("{\"x\":\"r\\u0065d\",\"n\":9}")
  let assert 3 = solve("{\"a\":{\"x\":\"red\",\"n\":2},\"n\":3}")
  let assert -7 = solve("-7")
  let assert 0 = solve("[]")
  let assert Error(_) = json.parse("[1.5]", value_decoder())
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
