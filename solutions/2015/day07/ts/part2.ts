import { arg, example } from "./aoc";

export function solve(input: string): number | string | bigint {
  const lines = input
    .trim()
    .split("\n")
    .map((it) => parseLine(it));
  const memo = new Map<string, number>();
  const initial = find(arg("wire", "a"));

  const val1 = valueOf(initial.key);
  const i = lines.findIndex((it) => it.key === "b");
  lines[i] = { key: "b", input: `${val1}` };

  memo.clear();

  return valueOf(initial.key);

  function find(key: string) {
    const result = lines.find((line) => line.key == key);
    if (!result) {
      throw new Error("cant find " + key);
    }

    return result;
  }

  function valueOf(key: string): number {
    if (memo.has(key)) {
      return memo.get(key)!;
    }
    const result = _valueOf(key);
    memo.set(key, result);
    return result;
  }

  function _valueOf(key: string): number {
    if (/\d+/.test(key)) return parseInt(key);
    const wire = find(key);
    if (/^\d+$/.test(wire.input)) return valueOf(wire.input);

    const [, andLeft, andRight] = wire.input.match(/(\w+) AND (\w+)/) ?? [];
    if (!!andLeft && !!andRight) {
      return valueOf(andLeft) & valueOf(andRight);
    }

    const [, orLeft, orRight] = wire.input.match(/(\w+) OR (\w+)/) ?? [];
    if (!!orLeft && !!orRight) {
      return valueOf(orLeft) | valueOf(orRight);
    }

    const [, notArg] = wire.input.match(/NOT (\w+)/) ?? [];
    if (!!notArg) {
      return ~valueOf(notArg) & 0xffff;
    }

    const [, lshiftLeft, lshiftRight] =
      wire.input.match(/(\w+) LSHIFT (\w+)/) ?? [];
    if (!!lshiftLeft && !!lshiftRight) {
      return (valueOf(lshiftLeft) << valueOf(lshiftRight)) & 0xffff;
    }

    const [, rshiftLeft, rshiftRight] =
      wire.input.match(/(\w+) RSHIFT (\w+)/) ?? [];
    if (!!rshiftLeft && !!rshiftRight) {
      return valueOf(rshiftLeft) >> valueOf(rshiftRight);
    }

    return valueOf(wire.input);
  }
}

const parseLine = (line: string): { key: string; input: string } => {
  const [input, key] = line.split(" -> ");
  return { input, key };
};
