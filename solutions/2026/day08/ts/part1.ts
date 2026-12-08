import { arg, example } from "./aoc";

export function solve(input: string): number | string | bigint {
  const [seed, _start, _length] = input
    .trimEnd()
    .split("\n")
    .map((it) => it.split(": ")[1]);
  const start = parseInt(_start);
  const length = parseInt(_length);

  let chars = seed.split("");

  for (let step = 1; step < 1000; step++) {
    const startPos = step - 1;
    const endPos = startPos - 1 + step;

    for (let i = endPos; i >= startPos; i--) {
      chars.push(chars[i]);
    }
  }

  const result: string[] = [];

  for (let p = start - 1; p < start - 1 + length; p++) {
    result.push(chars[p]);
  }

  return result.join("");
}
