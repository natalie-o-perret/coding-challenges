import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import intcode2019 as ic

type Instruction {
  Instruction(op: String, s: String, t: String)
}

fn instructions(run: Bool) -> List(Instruction) {
  let code =
    ["A", "B", "C"]
    |> list.index_map(fn(c, i) {
      let target = case i {
        0 -> "J"
        _ -> "T"
      }
      [
        Instruction("NOT", c, target),
        ..case i {
          0 -> []
          _ -> [Instruction("OR", "T", "J")]
        }
      ]
    })
    |> list.flatten
  list.append(code, [
    Instruction("AND", "D", "J"),
    ..case run {
      True -> [
        Instruction("NOT", "E", "T"),
        Instruction("NOT", "T", "T"),
        Instruction("OR", "H", "T"),
        Instruction("AND", "T", "J"),
      ]
      False -> []
    }
  ])
}

fn validate(code: List(Instruction), run: Bool) {
  let assert True = list.length(code) <= 15
  int.range(0, 512, Nil, fn(_, mask) {
    let registers =
      ["A", "B", "C", "D", "E", "F", "G", "H", "I"]
      |> list.index_map(fn(c, i) {
        #(c, int.bitwise_and(mask, int.bitwise_shift_left(1, i)) != 0)
      })
      |> dict.from_list
    let get = fn(r, c) {
      case dict.get(r, c) {
        Ok(v) -> v
        Error(_) -> False
      }
    }
    let expected =
      get(registers, "D")
      && !{ get(registers, "A") && get(registers, "B") && get(registers, "C") }
      && { !run || get(registers, "E") || get(registers, "H") }
    let result =
      list.fold(code, registers, fn(r, c) {
        let a = get(r, c.s)
        let b = get(r, c.t)
        dict.insert(r, c.t, case c.op {
          "NOT" -> !a
          "AND" -> a && b
          "OR" -> a || b
          _ -> panic as "Invalid spring operation"
        })
      })
    let assert True = get(result, "J") == expected
    Nil
  })
}

fn script(run: Bool) -> String {
  let code = instructions(run)
  validate(code, run)
  {
    list.map(code, fn(c) { c.op <> " " <> c.s <> " " <> c.t <> "\n" })
    |> string.concat
  }
  <> case run {
    True -> "RUN\n"
    False -> "WALK\n"
  }
}

pub fn answer(text: String, part2: Bool) -> Int {
  let inputs =
    script(part2)
    |> string.to_utf_codepoints
    |> list.map(string.utf_codepoint_to_int)
  let assert [damage, ..] = ic.execute(ic.parse(text), inputs) |> list.reverse
  let assert True = damage > 255
  damage
}

pub fn checks() {
  ic.self_test()
  validate(instructions(False), False)
  validate(instructions(True), True)
  let assert 334 = answer("3,0,1001,0,256,0,4,0,99", False)
  let assert 334 = answer("3,0,1001,0,256,0,4,0,99", True)
}
