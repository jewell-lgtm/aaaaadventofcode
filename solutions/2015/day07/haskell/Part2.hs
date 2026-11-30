module Part2 (solve) where

import Data.Bits (complement, shiftL, shiftR, (.&.), (.|.))
import qualified Data.Map as M -- lazy: values can refer to the map itself
import Data.Word (Word16)
import Text.Read (readMaybe)

data Expr
  = Value String
  | And String String
  | Or String String
  | Not String
  | LShift String Int
  | RShift String Int
  deriving (Show)

solve :: String -> String
solve input = show (signalAtWire overridden "a")
  where
    circuit = parseLines (lines input)
    a = signalAtWire circuit "a"
    -- part 2: feed part 1's `a` into wire b, then measure a again
    overridden = M.insert "b" (Value (show a)) circuit

parseLines :: [String] -> M.Map String Expr
parseLines ls = M.fromList (map parseLine (filter (not . null) ls))

parseLine :: String -> (String, Expr)
parseLine line = case words line of
  [a, "->", out] -> (out, Value a)
  [a, "AND", b, "->", out] -> (out, And a b)
  [a, "OR", b, "->", out] -> (out, Or a b)
  ["NOT", a, "->", out] -> (out, Not a)
  [a, "LSHIFT", n, "->", out] -> (out, LShift a (read n))
  [a, "RSHIFT", n, "->", out] -> (out, RShift a (read n))
  _ -> error ("can't parse: " ++ line)

signalAtWire :: M.Map String Expr -> String -> Word16
signalAtWire circuit wire = signals M.! wire
  where
    -- every wire's signal, each computed on first lookup (tying the knot)
    signals = M.map eval circuit

    -- "123" is a number, anything else is a wire name
    get x = case readMaybe x of
      Just n -> n
      Nothing -> signals M.! x

    eval (Value a) = get a
    eval (And a b) = get a .&. get b
    eval (Or a b) = get a .|. get b
    eval (Not a) = complement (get a)
    eval (LShift a n) = get a `shiftL` n
    eval (RShift a n) = get a `shiftR` n
