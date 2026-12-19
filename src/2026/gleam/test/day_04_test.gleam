import aoc
import day_04

pub fn part_one_test() -> Nil {
  let input = aoc.example("04-1")
  assert day_04.part_one(input) == Ok(16)
}

pub fn part_two_test() -> Nil {
  let input = aoc.example("04")
  assert day_04.part_two(input) == Error(Nil)
}
