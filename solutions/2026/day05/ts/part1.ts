import { arg, example } from "./aoc";

export function solve(input: string): number | string | bigint {
  const buttons = input
    .trimEnd()
    .split("\n")[0]
    .split(" ")
    .map((it) => parseButton(it));

  let seen = new Set<number>();
  for (const a of buttons) {
    pushButton([a]);
    for (const b of buttons) {
      pushButton([a, b]);
      for (const c of buttons) {
        pushButton([a, b, c]);
      }
    }
  }
  return [...seen].reduce((a, b) => a + b);

  function pushButton(buttons: Button[]) {
    // console.log("----");
    const result = buttons.reduce((acc, obj) => {
      // console.log("in", acc, obj.opCode, "out", obj.op(acc));
      return obj.op(acc);
    }, 0);
    seen.add(result);
  }
}

type Button = {
  opCode: string;
  op: (input: number) => number;
};

function parseButton(input: string): Button {
  if (/^\[\d+\]$/.test(input)) {
    const d = Number(input.slice(1, -1));
    return {
      opCode: input,
      op: (input) => {
        if (input == 0) {
          return d;
        } else {
          return Number(`${input}${d}`);
        }
      },
    };
  }

  if (/^\[\*\d+\]$/.test(input)) {
    const d = Number(input.slice(2, -1));
    return {
      opCode: input,
      op: (input) => d * input,
    };
  }

  if (/^\[\/\d+\]$/.test(input)) {
    const d = Number(input.slice(2, -1));
    return {
      opCode: input,
      op: (input) => {
        if (d == 0) {
          throw new Error("divide by zero");
        }
        return Math.floor(input / d);
      },
    };
  }

  if (/^\[\d->\d\]$/.test(input)) {
    const replace: string = input.slice(1, input.indexOf("-"));
    const replaceWith: string = input.slice(input.indexOf(">") + 1, -1);
    return {
      opCode: input,
      op: (input) => {
        const str = `${input}`;
        const out = str.replaceAll(replace, replaceWith);
        return Number(out);
      },
    };
  }

  if (/^\[oct\]$/.test(input)) {
    return {
      opCode: input,
      op: (input) => {
        return Number(input.toString(8));
      },
    };
  }

  if (/^\[bksp\]$/.test(input)) {
    return {
      opCode: input,
      op: (input) => {
        if (input == 0) {
          return 0;
        }
        const str = `${input}`;
        return Number(str.slice(0, -1));
      },
    };
  }

  throw new Error("unrecognised input" + input);
}
