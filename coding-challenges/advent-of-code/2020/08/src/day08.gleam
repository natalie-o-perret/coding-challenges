import gleam/dict
import gleam/int
import gleam/list
import gleam/set
import gleam/string

fn run(
  code: dict.Dict(Int, #(String, Int)),
  size: Int,
  flip: Int,
  pc: Int,
  acc: Int,
  seen: set.Set(Int),
) -> #(Bool, Int, Int) {
  case pc < 0 || pc >= size || set.contains(seen, pc) {
    True -> #(pc == size, acc, pc)
    False -> {
      let assert Ok(#(op, n)) = dict.get(code, pc)
      let op = case pc == flip {
        True ->
          case op {
            "jmp" -> "nop"
            _ -> "jmp"
          }
        False -> op
      }
      let next =
        pc
        + case op {
          "jmp" -> n
          _ -> 1
        }
      let acc =
        acc
        + case op {
          "acc" -> n
          _ -> 0
        }
      run(code, size, flip, next, acc, set.insert(seen, pc))
    }
  }
}

fn repair(code: dict.Dict(Int, #(String, Int)), size: Int, i: Int) -> Int {
  let assert True = i < size as "No single-instruction repair"
  let assert Ok(#(op, _)) = dict.get(code, i)
  case op {
    "acc" -> repair(code, size, i + 1)
    _ ->
      case run(code, size, i, 0, 0, set.new()) {
        #(True, acc, _) -> acc
        _ -> repair(code, size, i + 1)
      }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let instructions =
    text
    |> string.trim_end
    |> string.split("\n")
    |> list.index_map(fn(raw, i) {
      let assert [op, n] = string.split(string.trim_end(raw), " ")
      let chars = string.to_graphemes(n)
      let assert [sign, ..digits] = chars
      let assert True =
        list.contains(["acc", "jmp", "nop"], op)
        && { sign == "+" || sign == "-" }
        && digits != []
        && list.all(digits, fn(c) { string.contains("0123456789", c) })
      let assert Ok(value) = int.parse(n)
      #(i, #(op, value))
    })
  let code = dict.from_list(instructions)
  let size = list.length(instructions)
  case part {
    1 -> {
      let #(_, acc, pc) = run(code, size, -1, 0, 0, set.new())
      let assert True = pc >= 0 && pc <= size as "Invalid program counter"
      acc
    }
    _ -> repair(code, size, 0)
  }
}
