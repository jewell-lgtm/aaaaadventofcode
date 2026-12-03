import { arg, example } from "./aoc";

export function solve(input: string): number | string | bigint {
  const grid = input
    .trimEnd()
    .split("\n")
    .map((it) => it.split(""));

  let result = 0;

  for (let y = 0; y < grid.length; y++) {
    for (let x = 0; x < grid[y].length; x++) {
      const cell = grid[y][x];

      if (cell === "#") {
        console.log(`Tree ${x},${y}`);
      }
    }
  }

  return result;
}
