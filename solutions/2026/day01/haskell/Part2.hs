module Part2 (solve) where

import Aoc (arg, example)
import Data.Function ((&))
import Data.List (sortOn)
import qualified Data.Map.Strict as M

solve :: String -> String
solve input = show result
  where
    sorted = input & lines & map read & sortByFrequency id
    result = product (take 3 sorted)

-- direction: what to wrap each count in before comparing. `id` = as-is (ascending), `Down` = descending.
sortByFrequency :: (Ord k) => (Int -> k) -> [Int] -> [Int]
sortByFrequency direction xs = result
  where
    counts = frequencies xs
    sorted = sortOn (direction . snd) counts
    result = map fst sorted

frequencies :: [Int] -> [(Int, Int)]
frequencies xs = result
  where
    pairs = [(i, 1) | i <- xs]
    counts = M.fromListWith (+) pairs
    result = M.toList counts
