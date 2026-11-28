require "aoc"

def solve(input)
  lines = input
    .lines(chomp: true)
    .map do |line|
      line.split("x")
        .map { |c| Integer(c) }
    end
    .map do |l, w, h|
      side1 = l * w
      side2 = w * h
      side3 = h * l

      smallest = [side1, side2, side3].min

      side1 + side1 + side2 + side2 + side3 + side3 + smallest
    end
  lines.sum
end
