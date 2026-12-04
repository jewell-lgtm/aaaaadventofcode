from math import ceil

from aoc import arg, example


def solve(input: str) -> int | str:
    lines = input.rstrip("\n").split("\n")
    result = 0

    for line in lines:
        for s in range(1, len(line) + 1):
            if any_window_matches(line, s):
                result += s
                break

    return result


def any_window_matches(line, size):
    lines_to_check = get_to_check(line, size, set())
    if any(matches(l, l[:size]) for l in lines_to_check):
        return True
    return False


def get_to_check(line, size, found):
    if "?" not in line:
        return found | set([line])

    first_index = line.find("?") % size
    # every char at index % size MUST be '?' or at most one other char
    chars_at_index = set(every_n(line, size, first_index)) - set("?")

    if len(chars_at_index) <= 1:
        char = next(iter(chars_at_index), "r")
        new_line = replace_every_n(line, size, first_index, char)
        all_to_check = get_to_check(new_line, size, found)
        found |= all_to_check

    return found


def every_n(line, size, first_index):
    return line[first_index::size]


def replace_every_n(line, size, first_index, char):
    chars = list(line)
    chars[first_index::size] = char * len(chars[first_index::size])
    return "".join(chars)


def matches(line, window):
    for i in range(len(line)):
        # print(line[i], window[i % len(window)])
        if line[i] != window[i % len(window)]:
            return False

    return True
