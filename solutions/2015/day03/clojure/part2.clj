(ns part2
  (:require [aoc :refer [arg example]]
            [clojure.string :as str]))

(defn move [[x, y], c]
  (case c
    \^ [x (+ y 1)]
    \> [(+ x 1) y]
    \v [x (- y 1)]
    \< [(- x 1) y]))

(defn step [{:keys [turn pos-s pos-r seen]} c]
  (let [new-pos-s (if turn (move pos-s c) pos-s) new-pos-r (if turn pos-r (move pos-r c))]
    {:turn (not turn) :pos-s new-pos-s :pos-r new-pos-r :seen (conj seen new-pos-s new-pos-r)}))

(defn solve-line [line]
  (->> line
       (reduce step {:turn true :pos-s [0 0] :pos-r [0 0] :seen #{[0 0]}})
       (:seen)
       count))

(defn solve [input]
  (->> (str/split-lines input)
       (map solve-line)
       (reduce +)))
