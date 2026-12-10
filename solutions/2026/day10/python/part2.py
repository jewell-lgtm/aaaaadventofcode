from collections import deque
from functools import cache
import heapq


def solve(input: str) -> int | float | str:
    puzzles = [p.split("\n") for p in input.rstrip("\n").split("\n\n")]

    result = 1  # the puzzle multiplies the regions' answers together
    for puzzle in puzzles:
        result *= solve_puzzle(puzzle)

    return result


def solve_puzzle(puzzle):
    robots = find_pos(puzzle, "@")
    shelters = find_pos(puzzle, "S")
    to_shelter = distances_to_nearest_shelter(puzzle, shelters)

    def cost(state):
        """Fewest instructions that could possibly be left: one instruction moves every robot
        at most one step, so it's the furthest robot's distance from any shelter."""
        return max(to_shelter.get(robot, float("inf")) for robot in state)

    start = tuple(sorted(robots))
    queue = [(cost(start), 0, start)]  # (steps so far + estimate, steps so far, state), lowest first
    best_steps = {start: 0}  # fewest instructions found to reach each state

    while queue:
        _score, steps, state = heapq.heappop(queue)
        if cost(state) == 0:
            return steps  # every robot on a shelter (and never two on one cell)
        if steps > best_steps[state]:
            continue  # stale: a shorter way here was found after this was queued
        for move_robots in [up, down, left, right]:
            new_state = tuple(sorted(move_robots(puzzle, state)))
            if steps + 1 < best_steps.get(new_state, float("inf")):
                best_steps[new_state] = steps + 1
                heapq.heappush(queue, (steps + 1 + cost(new_state), steps + 1, new_state))

    return -1  # no solution found


def right(puzzle, robots):
    return move(puzzle, robots, 1, 0, "x", "desc")  # rightmost robots move first


def left(puzzle, robots):
    return move(puzzle, robots, -1, 0, "x", "asc")  # leftmost first


def up(puzzle, robots):
    return move(puzzle, robots, 0, -1, "y", "asc")  # topmost first (y grows downwards)


def down(puzzle, robots):
    return move(puzzle, robots, 0, 1, "y", "desc")  # bottommost first


def move(puzzle, robots, dx, dy, sorted_by, sort_dir):
    """Broadcast one step: every robot moves (dx, dy) if it can. Returns the new positions.

    Robots furthest along the direction move first, so one can step into the cell the robot
    ahead of it just left. A robot stays put if the target is off the map, a crystal, or occupied.
    """
    occupied = set(robots)
    moved = []
    for x, y in sort_by(robots, sorted_by, sort_dir):
        tx, ty = x + dx, y + dy
        if (
            0
            <= ty
            < len(
                puzzle
            )  # on the map vertically (negatives would wrap round in Python)
            and 0 <= tx < len(puzzle[ty])  # ...and horizontally
            and puzzle[ty][tx] != "#"
            and (tx, ty) not in occupied
        ):
            occupied.remove((x, y))
            occupied.add((tx, ty))
            moved.append((tx, ty))
        else:
            moved.append((x, y))
    return moved


def sort_by(points, axis, order="asc"):
    """Sort (x, y) points by one axis: sort_by(robots, "x", "desc") puts the rightmost first."""
    index = {"x": 0, "y": 1}[axis]
    return sorted(points, key=lambda point: point[index], reverse=(order == "desc"))


def distances_to_nearest_shelter(puzzle, shelters):
    h = len(puzzle)
    w = len(puzzle[0])
    distances = {shelter: 0 for shelter in shelters}
    queue = deque(shelters)
    while queue:
        x, y = queue.popleft()
        for dx, dy in [(0, -1), (1, 0), (0, 1), (-1, 0)]:
            new_pos = (x + dx, y + dy)
            if not (0 <= new_pos[0] < w and 0 <= new_pos[1] < h):
                continue  # off the map
            if new_pos in distances or puzzle[new_pos[1]][new_pos[0]] == "#":
                continue  # already reached, or a crystal
            distances[new_pos] = distances[(x, y)] + 1
            queue.append(new_pos)
    return distances


def find_pos(puzzle, match):
    result = []
    for y, line in enumerate(puzzle):
        for x, char in enumerate(line):
            if char == match:
                result.append((x, y))

    return result


def find_distance(puzzle, robot, shelter, best_distances):
    if not best_distances:
        grid = puzzle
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
