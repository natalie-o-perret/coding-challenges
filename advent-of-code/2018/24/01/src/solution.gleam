import aoc
import battle
import gleam/int
import gleam/io

fn solve(source: String) -> Int {
  let #(winner, units) = battle.fight(battle.parse(source), 0)
  let assert True = winner >= 0
  units
}

pub fn main() {
  battle.check()
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
