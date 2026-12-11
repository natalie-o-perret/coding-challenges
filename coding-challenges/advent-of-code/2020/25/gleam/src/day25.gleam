import gleam/int
import gleam/list
import gleam/string

fn handshake(
  card: Int,
  door: Int,
  value: Int,
  encryption: Int,
  remaining: Int,
) -> Int {
  case value == card {
    True -> encryption
    False -> {
      let assert True = remaining > 0 as "Public key outside subject subgroup"
      handshake(
        card,
        door,
        value * 7 % 20_201_227,
        encryption * door % 20_201_227,
        remaining - 1,
      )
    }
  }
}

pub fn solve(source: String, _part: Int) -> String {
  let keys =
    source
    |> string.replace("\r", " ")
    |> string.replace("\n", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
    |> list.map(fn(s) {
      let assert True =
        list.all(string.to_utf_codepoints(s), fn(cp) {
          let c = string.utf_codepoint_to_int(cp)
          c >= 48 && c <= 57
        })
      let assert Ok(n) = int.parse(s)
      let assert True = n > 0 && n < 20_201_227
      n
    })
  let assert [card, door] = keys as "Expected two public keys"
  handshake(card, door, 1, 1, 20_201_227) |> int.to_string
}

pub fn check() {
  let assert "14897079" = solve("5764801\n17807724", 1)
  let assert "1" = solve("1\n7", 1)
  let assert "49" = solve("7\n49", 1)
}
