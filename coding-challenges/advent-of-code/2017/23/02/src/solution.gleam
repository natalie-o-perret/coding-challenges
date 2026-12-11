import aoc
import aoc2017/vm
import gleam/int
import gleam/io

pub fn main() {
  let assert 1 = vm.mul_count("set h 2\nmul h 3\nsub h -1")
  let assert 7 = vm.coprocessor("set h 2\nmul h 3\nsub h -1")
  io.println("Gleam: " <> int.to_string(vm.coprocessor(aoc.read_input())))
}
