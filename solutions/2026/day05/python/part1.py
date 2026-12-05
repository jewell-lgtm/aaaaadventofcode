import re
from dataclasses import dataclass

from aoc import arg, example


def solve(input: str) -> int | str:
    buttons = [parse_button(b) for b in input.strip().split(" ")]

    print(buttons)

    return 0


def parse_button(input):
    if re.match(r"^\[\d+\]$", input):
        raise Literal(divide)
    raise input


@dataclass
class Button:
    type: string
    val: int

    def apply(self, x: int) -> int:
        match self.type:
            case "divide"
                x // self.val
