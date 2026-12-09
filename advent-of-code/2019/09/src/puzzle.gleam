import gleam/int
import gleam/list
import intcode2019 as ic

pub fn solve(text: String, part: Int) -> String {
  let assert Ok(output) = list.last(ic.execute(ic.parse(text), [part]))
  int.to_string(output)
}

pub fn check() -> Bool {
  ic.self_test()
  let q = [
    109,
    1,
    204,
    -1,
    1001,
    100,
    1,
    100,
    1008,
    100,
    16,
    101,
    1006,
    101,
    0,
    99,
  ]
  ic.execute(q, []) == q
  && ic.execute([1102, 34_915_192, 34_915_192, 7, 4, 7, 99, 0], [])
  == [1_219_070_632_396_864]
  && solve("109,1,203,2,204,2,99", 2) == "2"
}
