import aoc
import aoc2017/vm
import gleam/int
import gleam/io

pub fn main() {
  let assert 1 = vm.duet("jgz p 2\nrcv a\nsnd 7")
  let assert 2 = vm.duet("snd 0\nrcv a\nsnd a\nrcv b")
  let assert 4 =
    vm.recover(
      "set a 1\nadd a 2\nmul a a\nmod a 5\nsnd a\nset a 0\nrcv a\njgz a -1\nset a 1\njgz a -2",
    )
  let assert 3 = vm.duet("snd 1\nsnd 2\nsnd p\nrcv a\nrcv b\nrcv c\nrcv d")
  io.println("Gleam: " <> int.to_string(vm.duet(aoc.read_input())))
}
