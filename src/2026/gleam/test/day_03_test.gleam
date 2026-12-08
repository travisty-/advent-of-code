import aoc
import day_03

pub fn part_one_test() -> Nil {
  let input = aoc.example("03-1")
  assert day_03.part_one(input) == Ok(5)
}

pub fn part_two_test() -> Nil {
  let input = aoc.example("03")
  assert day_03.part_two(input) == Error(Nil)
}
