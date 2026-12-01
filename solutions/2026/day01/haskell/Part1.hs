module Part1 (solve) where

import Aoc (arg, example)
import Data.Function ((&))
import Data.List (sortOn)
import qualified Data.Map.Strict as M
import Data.Ord (Down (..))

solve :: String -> String
solve input = show result
  where
    sorted = input & lines & map read & sortByFrequency
    result = product (take 3 sorted)

sortByFrequency :: [Int] -> [Int]
sortByFrequency xs = result
  where
    counts = frequencies xs
    sorted = sortOn (Down . snd) counts
    result = map fst sorted

frequencies :: [Int] -> [(Int, Int)]
frequencies xs = result
  where
    pairs = [(i, 1) | i <- xs]
    counts = M.fromListWith (+) pairs
    result = M.toList counts
