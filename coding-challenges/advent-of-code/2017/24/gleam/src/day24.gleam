import gleam/int
import gleam/list
import gleam/string

pub fn bridges(source: String) -> #(Int, Int) {
  let components =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.index_map(fn(line, i) {
      let assert [a, b] = string.split(line, "/")
      let assert Ok(a) = int.parse(a)
      let assert Ok(b) = int.parse(b)
      let assert True = a >= 0 && b >= 0
      #(i, a, b)
    })
  let #(strongest, _, longest) = visit(components, 0)
  #(strongest, longest)
}

fn visit(components: List(#(Int, Int, Int)), port: Int) -> #(Int, Int, Int) {
  list.fold(components, #(0, 0, 0), fn(best, c) {
    case c.1 == port || c.2 == port {
      False -> best
      True -> {
        let next = case c.1 == port {
          True -> c.2
          False -> c.1
        }
        let child =
          visit(list.filter(components, fn(other) { other.0 != c.0 }), next)
        let strength = c.1 + c.2
        let #(length, longest) = case
          child.1 + 1 > best.1
          || child.1 + 1 == best.1
          && strength + child.2 > best.2
        {
          True -> #(child.1 + 1, strength + child.2)
          False -> #(best.1, best.2)
        }
        #(int.max(best.0, strength + child.0), length, longest)
      }
    }
  })
}
