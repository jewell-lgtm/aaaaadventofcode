from enum import Enum

from aoc import arg, example


def solve(input: str) -> int | str:
    grid = Grid(input.rstrip("\n").split("\n"))

    steps = 0
    while add_traces(grid):
        steps += 1

    result = 0

    for x, y, char in grid.cells():
        result += score(x, y, char)

    return result


BASE_PRINT_TIME = {"|": 2, "-": 3, "F": 5, "7": 7, "L": 11, "J": 13}


def score(x, y, char):
    if char not in BASE_PRINT_TIME:
        return 0
    position_factor = 1 * (y + 1) + 1000 * x
    return BASE_PRINT_TIME[char] * position_factor


def add_traces(grid):
    before = list(grid.lines)

    for x, y, char in grid.cells():
        if char != ".":
            continue
        could_connect = []
        must_connect = set()

        for direction, nx, ny, nchar in grid.neighbours(x, y):
            if nchar == "#":
                continue
            if nchar == ".":
                could_connect.append(direction)
            elif direction in POINTS_BACK[nchar]:
                could_connect.append(direction)
                must_connect.add(direction)

        if len(must_connect) == 2:
            grid.set(x, y, shape_for(must_connect))
        elif len(could_connect) == 2:
            grid.set(x, y, shape_for(could_connect))

    return grid.lines != before


class Direction(Enum):
    UP = (0, -1)
    RIGHT = (1, 0)
    DOWN = (0, 1)
    LEFT = (-1, 0)


POINTS_BACK = {
    "F": {Direction.UP, Direction.LEFT},
    "-": {Direction.LEFT, Direction.RIGHT},
    "|": {Direction.UP, Direction.DOWN},
    "7": {Direction.UP, Direction.RIGHT},
    "L": {Direction.DOWN, Direction.LEFT},
    "J": {Direction.DOWN, Direction.RIGHT},
}


OPPOSITE = {
    Direction.UP: Direction.DOWN,
    Direction.DOWN: Direction.UP,
    Direction.LEFT: Direction.RIGHT,
    Direction.RIGHT: Direction.LEFT,
}


def shape_for(directions):
    """The trace that connects in exactly these two directions (it points back from the opposite ones)."""
    wanted = {OPPOSITE[d] for d in directions}
    return next(c for c, back in POINTS_BACK.items() if back == wanted)


class Grid:
    def __init__(self, lines: list[str]):
        self.lines = lines
        self.height = len(lines)
        self.width = len(lines[0]) if lines else 0

    def set(self, x, y, char):
        line = self.lines[y]
        self.lines[y] = line[:x] + char + line[x + 1 :]

    def cells(self):
        for y, line in enumerate(self.lines):
            for x, char in enumerate(line):
                yield x, y, char

    def neighbours(self, x, y):
        return [
            (d, x + dx, y + dy, self.lines[y + dy][x + dx])
            for d in Direction
            for dx, dy in [d.value]
            if 0 <= x + dx < self.width and 0 <= y + dy < self.height
        ]


def todo(msg: str = "not implemented"):
    raise NotImplementedError(msg)
