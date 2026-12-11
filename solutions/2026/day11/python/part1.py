from parsy import generate, regex, string

from aoc import arg, example


def solve(input: str) -> int | str:
    program = program_parser.parse(input.rstrip("\n"))
    acc = 2026
    for step in program:
        acc = step(acc)
    return acc


number = regex(r"-?[0-9]+").map(int)

add_acc = (string("acc + ") >> number).map(lambda n: lambda acc: acc + n)
sub_from = (number << string(" - acc")).map(lambda n: lambda acc: n - acc)
op = add_acc | sub_from

cond = (string(" if acc < ") >> number).map(lambda t: lambda acc: acc < t) | (
    string(" if acc > ") >> number
).map(lambda t: lambda acc: acc > t)


@generate
def instruction():
    yield string("acc = ")
    apply = yield op
    check = yield cond.optional()
    if check is None:
        return apply
    return lambda acc, apply=apply, check=check: apply(acc) if check(acc) else acc


program_parser = instruction.sep_by(string("\n"))
