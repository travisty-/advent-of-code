import aoc
import day_02

pub fn part_one_test() -> Nil {
  let input = aoc.example("02-1")
  assert day_02.part_one(input) == Ok(16)
}

pub fn part_two_test() -> Nil {
  let input = aoc.example("02")
  assert day_02.part_two(input) == Error(Nil)
}
