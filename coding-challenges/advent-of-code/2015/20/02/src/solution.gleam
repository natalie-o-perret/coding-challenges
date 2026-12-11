import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

type Array

type Option {
  Default(Int)
}

@external(erlang, "array", "new")
fn array_new(size: Int, options: List(Option)) -> Array

@external(erlang, "array", "get")
fn get(index: Int, array: Array) -> Int

@external(erlang, "array", "set")
fn set(index: Int, value: Int, array: Array) -> Array

fn parse(text: String) -> Result(Int, Nil) {
  let text = string.trim(text)
  case
    text != ""
    && list.all(string.to_utf_codepoints(text), fn(c) {
      let c = string.utf_codepoint_to_int(c)
      c >= 48 && c <= 57
    })
  {
    False -> Error(Nil)
    True -> {
      case int.parse(text) {
        Ok(value) if value > 0 -> Ok(value)
        _ -> Error(Nil)
      }
    }
  }
}

fn deliver(house: Int, last: Int, elf: Int, gift: Int, houses: Array) -> Array {
  case house > last {
    True -> houses
    False ->
      deliver(
        house + elf,
        last,
        elf,
        gift,
        set(house, get(house, houses) + gift, houses),
      )
  }
}

fn elves(elf: Int, limit: Int, factor: Int, cap: Int, houses: Array) -> Array {
  case elf > limit {
    True -> houses
    False -> {
      let last = case cap {
        0 -> limit
        _ -> int.min(limit, elf * cap)
      }
      elves(
        elf + 1,
        limit,
        factor,
        cap,
        deliver(elf, last, elf, factor * elf, houses),
      )
    }
  }
}

fn sieve(limit: Int, factor: Int, cap: Int) -> Array {
  elves(1, limit, factor, cap, array_new(limit + 1, [Default(0)]))
}

fn earliest(house: Int, target: Int, houses: Array) -> Int {
  case get(house, houses) >= target {
    True -> house
    False -> earliest(house + 1, target, houses)
  }
}

fn solve(target: Int, factor: Int, cap: Int) -> Int {
  let assert True = target > 0 as "Target must be positive"
  // The house's own elf guarantees a result within this bound.
  let bound = { target - 1 } / factor + 1
  earliest(1, target, sieve(bound, factor, cap))
}

pub fn main() {
  let assert 8 = solve(150, 10, 0)
  let assert 8 = solve(150, 11, 50)
  list.each([#(10, 0), #(11, 50)], fn(config) {
    let #(factor, cap) = config
    let houses = sieve(100, factor, cap)
    int.range(1, 101, Nil, fn(_, house) {
      let expected =
        int.range(1, house + 1, 0, fn(sum, elf) {
          case house % elf == 0 && { cap == 0 || house / elf <= cap } {
            True -> sum + factor * elf
            False -> sum
          }
        })
      let assert True = get(house, houses) == expected
      Nil
    })
    list.each([1, factor, factor + 1, 149, 150, 151, 910, 1001], fn(target) {
      let assert True =
        solve(target, factor, cap) == earliest(1, target, houses)
    })
  })
  let assert 781 = get(51, sieve(51, 11, 50))
  let assert 1023 = get(50, sieve(50, 11, 50))
  let assert 910 = get(36, sieve(36, 10, 0))
  list.each(["", "0", "-1", "+1", "1 2", "1.5"], fn(text) {
    let assert Error(_) = parse(text)
  })
  let assert Ok(target) = parse(aoc.read_input())
    as "Expected one positive integer"
  io.println("Gleam: " <> int.to_string(solve(target, 11, 50)))
}
