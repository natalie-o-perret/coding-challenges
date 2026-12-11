import aoc
import gleam/int
import gleam/io
import gleam/string

fn find_advent_coin(secret_key: String) -> Int {
  mine_coin(secret_key, 1)
}

fn mine_coin(secret_key: String, number: Int) -> Int {
  case aoc.md5_bytes(secret_key <> int.to_string(number)) {
    <<0, 0, 0, _:bytes>> -> number
    _ -> mine_coin(secret_key, number + 1)
  }
}

pub fn main() {
  let assert 9 = find_advent_coin("abcdef674283")

  let answer = find_advent_coin(string.trim(aoc.read_input()))
  io.println("Gleam: " <> int.to_string(answer))
}
