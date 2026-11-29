(ns part1
  (:require [aoc :refer [arg example]]
            [clojure.string :as str]))

(defn move [[x, y], c]
  (case c
    \^ [x (+ y 1)]
    \> [(+ x 1) y]
    \v [x (- y 1)]
    \< [(- x 1) y]))

(defn step [{:keys [pos seen]} c]
  (let [new-pos (move pos c)]
    {:pos new-pos :seen (conj seen new-pos)}))

(defn solve-line [line]
  (->> line
       (reduce step {:pos [0 0] :seen #{[0 0]}})
       (:seen)
       count))

(defn solve [input]
  (->> (str/split-lines input)
       (map solve-line)
       (reduce +)))
