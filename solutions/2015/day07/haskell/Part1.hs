module Part1 (solve) where

import Aoc (arg, example)
import qualified Data.Map.Strict as M
import qualified Data.Set as S
import Data.Word (Word16)

solve :: String -> String
solve input = show result
  where
    ls = lines input
    map = parse_lines ls
    result = signal_at_wire map "a"

parse_lines :: [String] -> M.Map String (S.Set String)
parse_lines ls = M.empty

signal_at_wire :: String -> M.Map String (S.Set String) -> Word16
signal_at_wire wire = 0
