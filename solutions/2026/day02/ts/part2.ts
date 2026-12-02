import { arg, example } from "./aoc";

export function solve(input: string): number | string | bigint {
  console.log({ input });
  let program = input.trim();

  const order = "roygbv";
  const pattern = order + order;
  const distances = new Map<string, number>();

  for (let i = 0; i < order.length; i++) {
    for (let j = 1; j <= order.length; j++) {
      const from = pattern[i];
      const to = pattern[i + j];

      const key = from + to;
      distances.set(key, j);
    }
  }

  let result = 0;

  let from = "r";

  while (program.length > 0) {
    let bestIndex = -1;
    let bestDistance = -1;
    for (let i = 0; i < program.length; i++) {
      const to = program[i];
      const key = from + to;
      const distance = distances.get(key)!;
      if (distance > bestDistance) {
        bestIndex = i;
        bestDistance = distance;
      }
    }
    const removed = getAndRemoveCharAt(bestIndex);
    from = removed;
    result += bestDistance;
  }

  return result;

  function getAndRemoveCharAt(index: number) {
    if (index >= program.length) {
      throw new Error("no char");
    }
    const char = program[index];
    program = program.slice(0, index) + program.slice(index + 1);
    return char;
  }
}
