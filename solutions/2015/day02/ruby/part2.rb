require "aoc"

def solve(input)
  lines = input
    .lines(chomp: true)
    .map { |line| line.split("x").map { |c| Integer(c) } }
    .map do |l, w, h|
      sides = [l, w, h].combination(2).sort_by { |x, y| x + y }
      vol = l * w * h
      shortest_per = sides[0].inject(:+)*2

      shortest_per + vol
    end
  lines.sum
end
