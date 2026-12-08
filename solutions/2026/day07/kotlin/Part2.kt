package part2

import aoc.*
import kotlin.math.abs
import kotlin.math.roundToLong

// part 2: every line is a linear equation; eliminate unknowns until one says c·X = rhs
fun solve(input: String): Any {
    val lines = input.trimEnd().lines()
    val x = solveFor("X", lines.map { parseEquation(it, axis = 0) })
    val y = solveFor("X", lines.map { parseEquation(it, axis = 1) })
    return "${x.roundToLong()},${y.roundToLong()}"
}

/**
 * Gaussian elimination: remove every unknown except [target] until an equation has only [target]
 * left.
 */
fun solveFor(target: String, equations: List<Equation>): Double {
    var lines = equations

    fun targetEquation() = lines.firstOrNull { it.coeffs.keys == setOf(target) } // c·target = rhs

    while (targetEquation() == null) {
        // fewest unknowns first: it copies the least into the other equations
        val pivot =
            lines.filter { it.coeffs.keys.any { k -> k != target } }.minByOrNull { it.coeffs.size }
                ?: error("stuck: $target isn't determined by these equations")
        val u = pivot.coeffs.keys.first { it != target } // never remove the one we want
        lines = lines.mapNotNull {
            if (it === pivot) null else it.removeCoeff(pivot, u)
        }
    }

    val eq = targetEquation()!!
    return eq.rhs / eq.coeffs.getValue(target)
}

/** Use [pivot] to remove unknown [u] from this equation. null if nothing is left (0 = 0). */
fun Equation.removeCoeff(pivot: Equation, u: String): Equation? {
    val factor =
        coeffs.getOrDefault(u, 0.0) / pivot.coeffs.getValue(u) // 0 if this doesn't mention u
    val newCoeffs =
        (coeffs.keys + pivot.coeffs.keys)
            .associateWith { v ->
                coeffs.getOrDefault(v, 0.0) - factor * pivot.coeffs.getOrDefault(v, 0.0)
            }
            .filterValues {
                abs(it) > 1e-9
            } // drop unknowns that cancelled (floating-point near-zero too)

    val newRhs = rhs - factor * pivot.rhs // same subtraction, on the right-hand side

    return if (newCoeffs.isEmpty()) null else Equation(newCoeffs, newRhs)
}

data class Equation(
    val coeffs: Map<String, Double>,
    val rhs: Double,
)

private val AT = Regex("""(\w+) is at (-?\d+),(-?\d+)""")
private val OFFSET = Regex("""(\w+) is ([+-]\d+),([+-]\d+) from (\w+)""")
private val BETWEEN = Regex("""(\w+) is between (\w+) and (\w+)""")

/** One input line -> its equation for one axis (0 = x, 1 = y). */
fun parseEquation(line: String, axis: Int): Equation {
    AT.matchEntire(line)?.destructured?.let { (key, x, y) ->
        // 1·key = x
        return Equation(mapOf(key to 1.0), listOf(x, y)[axis].toDouble())
    }
    OFFSET.matchEntire(line)?.destructured?.let { (key, dx, dy, from) ->
        // key = from + dx   ->   1·key − 1·from = dx
        return Equation(mapOf(key to 1.0, from to -1.0), listOf(dx, dy)[axis].toDouble())
    }
    BETWEEN.matchEntire(line)?.destructured?.let { (key, a, b) ->
        // key = (a + b) / 2   ->   2·key − 1·a − 1·b = 0
        return Equation(mapOf(key to 2.0, a to -1.0, b to -1.0), 0.0)
    }
    error("unknown rule: $line")
}
