from aoc import arg, example


def solve(input: str) -> int | str:
    grid = input.rstrip("\n").split("\n")

    result = 0

    trees = set()

    for y in range(len(grid)):
        for x in range(len(grid[y])):
            if grid[y][x] == "#":
                trees.add((x, y))

    for tree in trees:
        # print(tree)
        y = tree[0]
        x = tree[1]
        distx = 0
        for neighbour_r_x in range(x + 1, len(grid[y])):
            distx += 1
            if (y, neighbour_r_x) not in trees:
                continue
            # print(f"neighbor is at {x=},{y=}")
            if (y, x + distx) in trees:
                if (y + distx, x) in trees:
                    if (y + distx, x + distx) in trees:
                        # print("square! {x=},{y=}")
                        result += 1

    return result
