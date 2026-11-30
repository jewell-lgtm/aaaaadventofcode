% Part 1. Octave wants one function per file, named after the file.
% Helpers: aoc.example(), aoc.arg('size', 71). Local functions go below.
function answer = part2(input)
  lines = strsplit(regexprep(input, "\n+$", ""), "\n");
  grid = zeros(1000,1000);

  for i = 1:numel(lines)
    line = lines{i};
    operation = regexp(line, 'on|off|toggle', 'match', 'once');
    [sx, sy, ex, ey] = num2cell(str2double(regexp(line, '\d+', 'match'))+1){:};


    switch operation
    case 'on'
      grid(sx:ex,sy:ey) += 1;
case 'off'
      grid(sx:ex,sy:ey) = max(grid(sx:ex,sy:ey) - 1, 0);
case 'toggle'
      grid(sx:ex,sy:ey) += 2;
    end

  end

  answer = sum(grid(: ));
end
