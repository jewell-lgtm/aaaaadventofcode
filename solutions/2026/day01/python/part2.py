import math
from collections import Counter


def solve(input: str) -> int | str:
    lines = input.rstrip("\n").split("\n")
    most = [int(i) for i, _ in Counter(lines).most_common()[-3:]]
    return math.prod(most)
