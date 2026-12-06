import { arg, example } from "./aoc";

export function solve(input: string): number | string | bigint {
  const wires = input
    .trimEnd()
    .split("\n")
    .reduce((acc, obj) => addWires(obj, acc), new Map<string, Set<string>>());

  const corners = ([...wires] as [string, Set<string>][])
    .filter(([, set]) => set.size == 2)
    .map((it) => it[0]);

  const distances = new Map<string, number>();

  // find the spot that is the same distance to all corners
  for (const wire of wires.keys()) {
    if (wires.get(wire)!.size !== 4) continue;
    const distances = new Set<number>();
    for (const corner of corners) {
      distances.add(dist(wire, corner));
    }
    if (distances.size == 1) {
      return wire;
    }
  }

  throw new Error("has no middle!");

  function dist(fromWire: string, toWire: string): number {
    const key = [fromWire, toWire].toSorted().join(":");
    if (distances.has(key)) {
      return distances.get(key)!;
    }
    // set distances of all connections to from to 1
    // set distances to all connections from unseen from's connections to 2
    // set distances to all their connections to three
    // ...
    // stop when distances contains [from:to]

    let stepsTaken = 0;
    let toCheck = [...wires.get(fromWire)!];
    const fromToKey = [fromWire, toWire].toSorted().join(":");
    const seen = new Set<string>();

    while (!distances.has(fromToKey)) {
      stepsTaken++;
      const checkNext = [] as string[];
      for (const connection of toCheck) {
        if (seen.has(connection)) continue;
        const connKey = [fromWire, connection].toSorted().join(":");
        seen.add(connection);
        distances.set(connKey, stepsTaken);
        checkNext.push(...wires.get(connection)!);
      }

      toCheck = checkNext;
    }

    return distances.get(key)!;
  }
}

function addWires(
  line: string,
  map: Map<string, Set<string>>,
): Map<string, Set<string>> {
  const [l, r] = line.split("-");

  for (const rr of r.split(",")) {
    if (!map.has(l)) {
      map.set(l, new Set());
    }
    map.get(l)!.add(rr);
    if (!map.has(rr)) {
      map.set(rr, new Set());
    }
    map.get(rr)!.add(l);
  }

  return map;
}
