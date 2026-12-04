from math import ceil

from aoc import arg, example


def solve(input: str) -> int | str:
    barcode = input.replace("\n", "")
    for s in range(1, len(barcode) + 1):
        if any_window_matches(barcode, s):
            return s
    return -1


def any_window_matches(line, size):
    lines_to_check = get_to_check(line, size, set())
    if any(matches(l, l[:size]) for l in lines_to_check):
        return True
    return False


def get_to_check(line, size, found):
    while "?" in line:
        first_index = line.find("?") % size
        # every char at index % size MUST be '?' or at most one other char
        chars_at_index = set(every_n(line, size, first_index)) - set("?")

        if len(chars_at_index) > 1:
            return found  # two different colours: this size can't work

        char = next(iter(chars_at_index), "r")
        line = replace_every_n(line, size, first_index, char)

    return found | set([line])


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
