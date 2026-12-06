import aoc
import aoc/parse
import gleam/dict
import gleam/int
import gleam/list
import gleam/pair

pub fn main() -> Nil {
  aoc.run("02", part_one, part_two)
}

pub fn part_one(input: String) -> Result(Int, Nil) {
  parse.chars(input)
  |> list.fold(#("r", 0), travel)
  |> pair.second
  |> Ok
}

pub fn part_two(_input: String) -> Result(Int, Nil) {
  Error(Nil)
}

fn travel(acc: #(String, Int), next: String) -> #(String, Int) {
  let scores =
    dict.from_list([
      #("r", 0),
      #("o", 1),
      #("y", 2),
      #("g", 3),
      #("b", 4),
      #("v", 5),
    ])

  let size = dict.size(scores)

  let #(cur, total) = acc
  let assert Ok(cur_idx) = dict.get(scores, cur)
  let assert Ok(next_idx) = dict.get(scores, next)
  let assert Ok(offset) = int.modulo(next_idx - cur_idx, size)

  let distance = case offset {
    0 -> size
    n -> n
  }

  #(next, total + distance)
}
