import aoc
import aoc/parse
import gleam/bool
import gleam/int
import gleam/list

pub fn main() -> Nil {
  aoc.run("04", part_one, part_two)
}

pub fn part_one(input: String) -> Result(Int, Nil) {
  input
  |> parse.grid
  |> list.map(min_instructions)
  |> int.sum
  |> Ok
}

pub fn part_two(input: String) -> Result(Int, Nil) {
  input
  |> parse.grid
  |> list.flatten
  |> min_instructions
  |> Ok
}

fn min_instructions(colors: List(String)) -> Int {
  min_instructions_loop(colors, 1)
}

fn min_instructions_loop(colors: List(String), width: Int) -> Int {
  let chunks = list.sized_chunk(colors, width)

  case is_printable(chunks) {
    True -> width
    False -> min_instructions_loop(colors, width + 1)
  }
}

fn is_printable(chunks: List(List(String))) -> Bool {
  let firsts = list.filter_map(chunks, list.first)
  let rests = list.filter_map(chunks, list.rest)

  use <- bool.guard(when: rests == [], return: True)

  let colors =
    firsts
    |> list.filter(fn(color) { color != "?" })
    |> list.unique

  case colors {
    [] | [_] -> is_printable(rests)
    _ -> False
  }
}
