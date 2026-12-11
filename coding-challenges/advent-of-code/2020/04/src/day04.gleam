import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn digits(s: String) -> Bool {
  s != ""
  && list.all(string.to_graphemes(s), fn(c) { string.contains("0123456789", c) })
}

fn number(s: String, lo: Int, hi: Int) -> Bool {
  case digits(s), int.parse(s) {
    True, Ok(n) -> n >= lo && n <= hi
    _, _ -> False
  }
}

fn field(p: dict.Dict(String, String), k: String) -> String {
  let assert Ok(v) = dict.get(p, k)
  v
}

fn valid(p: dict.Dict(String, String)) -> Bool {
  let years =
    list.all(
      [#("byr", 1920, 2002), #("iyr", 2010, 2020), #("eyr", 2020, 2030)],
      fn(y) {
        let s = field(p, y.0)
        string.length(s) == 4 && number(s, y.1, y.2)
      },
    )
  let h = field(p, "hgt")
  let height = case string.ends_with(h, "cm"), string.ends_with(h, "in") {
    True, _ -> number(string.drop_end(h, 2), 150, 193)
    _, True -> number(string.drop_end(h, 2), 59, 76)
    _, _ -> False
  }
  let hair = field(p, "hcl")
  let pid = field(p, "pid")
  years
  && height
  && string.length(hair) == 7
  && string.starts_with(hair, "#")
  && list.all(string.to_graphemes(string.drop_start(hair, 1)), fn(c) {
    string.contains("0123456789abcdef", c)
  })
  && list.contains(
    ["amb", "blu", "brn", "gry", "grn", "hzl", "oth"],
    field(p, "ecl"),
  )
  && string.length(pid) == 9
  && digits(pid)
}

pub fn solve(text: String, part: Int) -> Int {
  let required = ["byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid"]
  text
  |> string.replace("\r\n", "\n")
  |> string.trim
  |> string.split("\n\n")
  |> list.fold(0, fn(total, block) {
    let fields =
      block
      |> string.replace("\n", " ")
      |> string.replace("\t", " ")
      |> string.split(" ")
      |> list.filter(fn(t) { t != "" })
      |> list.fold(dict.new(), fn(p, token) {
        let assert [key, value] = string.split(token, ":")
        let assert True =
          value != ""
          && { key == "cid" || list.contains(required, key) }
          && !dict.has_key(p, key)
        dict.insert(p, key, value)
      })
    let complete = list.all(required, fn(k) { dict.has_key(fields, k) })
    total
    + case complete && { part == 1 || valid(fields) } {
      True -> 1
      False -> 0
    }
  })
}
