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

  const sorted = [...counts.entries()].toSorted((a, b) => b[1] - a[1]);

  return sorted[0][0] * sorted[1][0] * sorted[2][0];
}
