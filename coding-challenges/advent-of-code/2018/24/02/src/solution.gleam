import aoc
import battle
import gleam/int
import gleam/io

fn solve(source: String) -> Int {
  battle.minimum_winning_boost(battle.parse(source))
}

pub fn main() {
  battle.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
