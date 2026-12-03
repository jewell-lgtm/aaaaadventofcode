from aoc import arg, example


def solve(input: str) -> int | str:
    grid = input.rstrip("\n").split("\n")

    result = 0

    trees = set()
    squares = set()

    for y in range(len(grid)):
        for x in range(len(grid[y])):
            if grid[y][x] == "#":
                trees.add((y, x))

    # print(trees)

    # draw a line out right|0 and down|0 from tree
    # if we hit a tree draw down the amount right and left the amount down
    for a in trees:
        # print(a)
        ay = a[0]
        ax = a[1]

        for by in range(ay, len(grid)):
            for bx in range(ax, len(grid[0])):
                b = (by, bx)
                if a == b or b not in trees:
                    continue
                disty = by - ay
                distx = bx - ax

                c = (by + distx, bx - disty)
                d = (ay + distx, ax - disty)

                if c in trees:
                    if d in trees:
                        squares.add(tuple(sorted([a, b, c, d])))

    return len(squares)
