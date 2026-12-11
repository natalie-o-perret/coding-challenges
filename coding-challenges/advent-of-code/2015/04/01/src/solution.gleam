import aoc
import gleam/int
import gleam/io
import gleam/string

fn find_advent_coin(secret_key: String) -> Int {
  mine_coin(secret_key, 1)
}

fn mine_coin(secret_key: String, number: Int) -> Int {
  case aoc.md5_bytes(secret_key <> int.to_string(number)) {
    <<0:size(20), _:bits>> -> number
    _ -> mine_coin(secret_key, number + 1)
  }
}

pub fn main() {
  let assert "d41d8cd98f00b204e9800998ecf8427e" = aoc.md5("")
  let assert "900150983cd24fb0d6963f7d28e17f72" = aoc.md5("abc")
  let assert 3 = find_advent_coin("abcdef60904")

  let answer = find_advent_coin(string.trim(aoc.read_input()))
  io.println("Gleam: " <> int.to_string(answer))
}
