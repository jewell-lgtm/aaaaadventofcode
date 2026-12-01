import { arg, example } from "./aoc";

export function solve(input: string): number | string | bigint {
  const lines = input
    .trimEnd()
    .split("\n")
    .map((it) => parseInt(it));
  const counts = new Map<number, number>();

  for (const line of lines) {
    if (counts.has(line)) {
      counts.set(line, counts.get(line)! + 1);
    } else {
      counts.set(line, 1);
    }
  }

  const sorted = [...counts.entries()].toSorted((a, b) => a[1] > b[1]);

  console.log(sorted);

  return sorted[0][0] * sorted[1][0] * sorted[2][0];
}
