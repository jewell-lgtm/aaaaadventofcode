import math
from collections import Counter

from aoc import arg, example


def solve(input: str) -> int | str:
    lines = input.rstrip("\n").split("\n")
    most = [int(i) for i, _ in Counter(lines).most_common(3)]
    return math.prod(most)
