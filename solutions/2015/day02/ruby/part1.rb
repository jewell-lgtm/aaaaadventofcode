require "aoc"

def solve(input)
  lines = input
    .lines(chomp: true)
    .map { |line| line.split('x')
    .map { |c| Integer(c) } }
    .map { |l,w,h|
    side1 = l*w 
    side2 = w*h 
    side3 = h*l

    smallest = [side1,side2,side3].min

    side1+side1+side2+side2+side3+side3+smallest
  }
  lines.sum
end
