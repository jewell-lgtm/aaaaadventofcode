import { arg, example } from "./aoc";

export function solve(input: string): number | string | bigint {
  console.log({ input });
  const trimmed = input.trim();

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
  result += distances.get(`r${trimmed[0]}`)!;

  for (let k = 0; k < trimmed.length - 1; k++) {
    const from = trimmed[k];
    const to = trimmed[k + 1];
    const key = from + to;
    const dist = distances.get(key);
    // console.log({ from, to, key, dist });

    if (!dist) {
      throw new Error(`ruh roh ${key}`);
    }
    result += dist;
  }

  return result;
}
