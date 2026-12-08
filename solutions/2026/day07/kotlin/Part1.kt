package part1

import aoc.*

fun solve(input: String): Any {
    val ops = input.trimEnd().lines().associate(::parse)
    return ops.pos("SHOVEL")
}

fun Map<String, Op>.pos(key: String): Pos =
    when (val op = getValue(key)) {
        is Op.At -> op.pos
        is Op.Offset -> pos(op.from) + op.delta
        is Op.Between -> (pos(op.a) + pos(op.b)) / 2
    }

data class Pos(val x: Int, val y: Int) {
    operator fun plus(o: Pos) = Pos(x + o.x, y + o.y)

    operator fun div(n: Int) = Pos(x / n, y / n)

    override fun toString() = "$x,$y"
}

sealed interface Op {
    data class At(val pos: Pos) : Op

    data class Offset(val delta: Pos, val from: String) : Op

    data class Between(val a: String, val b: String) : Op
}

private val AT = Regex("""at (-?\d+),(-?\d+)""")
private val OFFSET = Regex("""([+-]\d+),([+-]\d+) from (\w+)""")
private val BETWEEN = Regex("""between (\w+) and (\w+)""")

fun parse(line: String): Pair<String, Op> {
    val (key, rest) = line.split(" is ", limit = 2)
    val op =
        AT.matchEntire(rest)?.destructured?.let { (x, y) -> Op.At(Pos(x.toInt(), y.toInt())) }
            ?: OFFSET.matchEntire(rest)?.destructured?.let { (dx, dy, from) ->
                Op.Offset(Pos(dx.toInt(), dy.toInt()), from)
            }
            ?: BETWEEN.matchEntire(rest)?.destructured?.let { (a, b) -> Op.Between(a, b) }
            ?: error("unknown opcode: $line")
    return key to op
}
