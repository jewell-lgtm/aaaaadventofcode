from collections import deque
from functools import cache


def solve(input: str) -> int | str:
    puzzles = [p.split("\n") for p in input.rstrip("\n").split("\n\n")]

    result = 1  # the puzzle multiplies the regions' answers together
    for puzzle in puzzles:
        result *= solve_puzzle(puzzle)

    return result


def solve_puzzle(puzzle):
    robots = find_pos(puzzle, "@")
    shelters = find_pos(puzzle, "S")
    distances = {}

    # cost = best distance for this robot + best distance for the rest of the robots
    robot_ids = [i for (i, _) in enumerate(robots)]
    shelter_ids = [i for (i, _) in enumerate(shelters)]

    @cache
    def cached_function(remaining_robots, remaining_shelters):
        if len(remaining_robots) == 0:
            return 0
        best = float("inf")
        robot = min(
            remaining_robots
        )  # which robot goes next doesn't matter: always take the same one
        for shelter in remaining_shelters:
            this_distance = find_distance(
                puzzle,
                robots[robot],
                shelters[shelter],
                distances.setdefault(robot, {}),
            )
            if this_distance is None:
                this_distance = float("inf")
            other_robots = remaining_robots - {robot}
            other_shelters = remaining_shelters - {shelter}
            best = min(
                best, this_distance + cached_function(other_robots, other_shelters)
            )

        return best

    return cached_function(frozenset(robot_ids), frozenset(shelter_ids))


def find_pos(puzzle, match):
    result = []
    for y, line in enumerate(puzzle):
        for x, char in enumerate(line):
            if char == match:
                result.append((x, y))

    return result


def find_distance(puzzle, robot, shelter, best_distances):
    if not best_distances:
        grid = puzzle  # already split into lines
        h = len(grid)
        w = len(grid[0])
        best_distances[robot] = 0
        queue = deque([robot])
        while queue:
            x, y = queue.popleft()
            for dx, dy in [(0, -1), (1, 0), (0, 1), (-1, 0)]:
                new_pos = (x + dx, y + dy)
                if not (0 <= new_pos[0] < w and 0 <= new_pos[1] < h):
                    continue  # off the map
                if new_pos in best_distances or grid[new_pos[1]][new_pos[0]] == "#":
                    continue  # already reached
                best_distances[new_pos] = best_distances[(x, y)] + 1
                queue.append(new_pos)

    return best_distances.get(shelter)
