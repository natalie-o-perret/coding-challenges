import aoc
import aoc2017/vm
import gleam/int
import gleam/io

pub fn main() {
  let assert -2 = vm.recover("set a -5\nmod a 3\nsnd a\nset b 1\nrcv b")
  let assert 4 =
    vm.recover(
      "set a 1\nadd a 2\nmul a a\nmod a 5\nsnd a\nset a 0\nrcv a\njgz a -1\nset a 1\njgz a -2",
    )
  let assert 3 = vm.duet("snd 1\nsnd 2\nsnd p\nrcv a\nrcv b\nrcv c\nrcv d")
  io.println("Gleam: " <> int.to_string(vm.recover(aoc.read_input())))
}
