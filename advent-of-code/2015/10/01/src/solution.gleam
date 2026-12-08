import aoc
import gleam/bit_array
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn valid_digits(text: BitArray) -> Bool {
  case text {
    <<digit, rest:bits>> if digit >= 48 && digit <= 57 -> valid_digits(rest)
    <<>> -> True
    _ -> False
  }
}

fn valid_input(text: String) -> Bool {
  text != "" && valid_digits(<<text:utf8>>)
}

fn look_and_say(text: BitArray) -> BitArray {
  case text {
    <<digit, rest:bits>> -> collect_runs(rest, digit, 1, 0, [], [])
    _ -> <<>>
  }
}

fn collect_runs(
  text: BitArray,
  digit: Int,
  count: Int,
  chunk_count: Int,
  chunks: List(BitArray),
  blocks: List(BitArray),
) -> BitArray {
  // Bound live run chunks before joining the generation.
  case chunk_count {
    1024 -> {
      let block = bit_array.concat(list.reverse(chunks))
      collect_runs(text, digit, count, 0, [], [block, ..blocks])
    }
    _ -> {
      case text {
        <<next, rest:bits>> if next == digit ->
          collect_runs(rest, digit, count + 1, chunk_count, chunks, blocks)
        _ -> {
          let total = int.to_string(count)
          let chunks = [<<total:utf8, digit>>, ..chunks]
          case text {
            <<next, rest:bits>> ->
              collect_runs(rest, next, 1, chunk_count + 1, chunks, blocks)
            _ -> {
              let block = bit_array.concat(list.reverse(chunks))
              bit_array.concat(list.reverse([block, ..blocks]))
            }
          }
        }
      }
    }
  }
}

fn length_after(text: BitArray, remaining: Int) -> Int {
  case remaining {
    0 -> bit_array.byte_size(text)
    _ -> length_after(look_and_say(text), remaining - 1)
  }
}

pub fn main() {
  list.each(
    [
      #("1", "11"),
      #("11", "21"),
      #("21", "1211"),
      #("1211", "111221"),
      #("111221", "312211"),
      #("", ""),
      #("111111111111", "121"),
    ],
    fn(example) {
      let #(source, expected) = example
      let assert True = look_and_say(<<source:utf8>>) == <<expected:utf8>>
    },
  )
  let assert True = valid_input("0123456789")
  let assert False = valid_input("")
  let assert False = valid_input("12x")
  let assert False = valid_input("\u{0661}")

  let input = string.trim(aoc.read_input())
  let assert True = valid_input(input)
    as "Input must be non-empty ASCII decimal digits"
  io.println("Gleam: " <> int.to_string(length_after(<<input:utf8>>, 40)))
}
