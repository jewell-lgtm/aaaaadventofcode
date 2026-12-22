" Sleigh: github.com/jewell-lgtm/sleigh. Keywords mirror KEYWORDS in src/parser.rs, builtins NAMES in src/builtins.rs.
if exists('b:current_syntax')
  finish
endif

syn keyword sleighKeyword fn memo type test
syn keyword sleighKeyword var return break continue
syn keyword sleighConditional match case if else
syn keyword sleighRepeat for in while
syn keyword sleighBoolean true false
syn keyword sleighSpecial it
syn keyword sleighLabel from with mod or to by within base

syn keyword sleighBuiltin words lines paragraphs ints chars split trim join str int len sum product count
syn keyword sleighBuiltin map filter fold reduce any all min max sort sortBy reverse first last take drop
syn keyword sleighBuiltin find nth iterate list set keys values replace base abs gcd lcm print trace zip
syn keyword sleighBuiltin enumerate flatten range stdin read env arg example
syn keyword sleighBuiltin num den floor ceil round get counts windows chunks transpose combinations permutations
syn keyword sleighBuiltin minBy maxBy groupBy sign pow sqrt digits startsWith endsWith indexOf unique takeWhile
syn keyword sleighBuiltin dropWhile slice repeat upper lower isDigit isAlpha isUpper isLower ord chr manhattan
syn keyword sleighBuiltin heap push pop shift matches md5 merge cycle inverse primes isPrime factorize divisors
syn keyword sleighBuiltin scan flatMap put tuple fail dot graph digraph disjoint unite group groupSize groups
" the prelude (src/prelude.slg)
syn keyword sleighBuiltin pairs sumBy grid dims neighbors4 neighbors8 findAll locate showGrid turnLeft turnRight
syn keyword sleighBuiltin bfs bfsFrom path floodfill components dfs toposort dijkstra cheapestPath astar bisect crt
syn keyword sleighConstant north east south west dirs4 dirs8

syn match sleighType '\<\u\w*\>'
syn match sleighFunction '\<\l\w*\ze('
syn match sleighFnDef '\<fn\s\+\zs\l\w*\ze\s*('
syn match sleighNumber '\<\d[0-9_]*\%(e\d\+\)\?\>'
syn match sleighOperator '|>\|=>\|\.\.<\?\|[-+*/%<>=!&|^~]\+'
syn match sleighWildcard '\<_\>'

syn match sleighEscape contained '\\.'
syn region sleighCapture contained matchgroup=sleighDelimiter start='{' end='}' contains=sleighCaptureType
syn match sleighCaptureType contained ':\zs\%(int\|char\|word\|str\)\>'
syn region sleighString start='"' skip='\\.' end='"' contains=sleighEscape,sleighCapture
syn match sleighChar "'\%(\\.\|[^'\\]\)'"

syn keyword sleighTodo contained TODO FIXME XXX NOTE
syn match sleighComment '#\[\@!.*$' contains=sleighTodo,@Spell

hi def link sleighKeyword Keyword
hi def link sleighConditional Conditional
hi def link sleighRepeat Repeat
hi def link sleighBoolean Boolean
hi def link sleighSpecial Special
hi def link sleighLabel Label
hi def link sleighBuiltin Function
hi def link sleighConstant Constant
hi def link sleighFunction Function
hi def link sleighFnDef Function
hi def link sleighType Type
hi def link sleighNumber Number
hi def link sleighOperator Operator
hi def link sleighWildcard Special
hi def link sleighEscape SpecialChar
hi def link sleighDelimiter Delimiter
hi def link sleighCapture Identifier
hi def link sleighCaptureType Type
hi def link sleighString String
hi def link sleighChar Character
hi def link sleighComment Comment
hi def link sleighTodo Todo

let b:current_syntax = 'sleigh'
