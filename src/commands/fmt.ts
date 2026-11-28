import { existsSync } from "fs";
import { basename, dirname, relative, resolve, sep } from "path";
import { findLang } from "../langs";
import { runner } from "../runner";
import { ROOT } from "../store";

/**
 * aoc fmt <file>: format stdin as the language of <file> using that language's formatter in its
 * container; formatted source on stdout. Editors pipe the buffer through this (conform in nvim).
 * The language is the first path segment that names a bank language: solutions/2015/day02/ruby/part1.rb.
 */
export async function fmtCommand(fileArg: string | undefined) {
  if (!fileArg) throw Object.assign(new Error("usage: aoc fmt <file> < source"), { name: "AocError" });
  const file = resolve(fileArg);
  const segs = relative(ROOT, file).split(sep);
  const i = segs.findIndex((s, k) => k < segs.length - 1 && findLang(s)?.id === s);
  const source = await Bun.stdin.text();
  if (i < 0) return process.stdout.write(source); // not inside a language dir: leave as is
  const lang = findLang(segs[i])!;
  const dir = dirname(file);
  const r = await (await runner(lang, existsSync(dir) ? dir : resolve(ROOT, ...segs.slice(0, i + 1)))).format(source, basename(file));
  if (!r.ok) {
    process.stderr.write(r.err || `${lang.id} formatter produced no output`);
    process.exit(1);
  }
  process.stdout.write(r.out);
}
