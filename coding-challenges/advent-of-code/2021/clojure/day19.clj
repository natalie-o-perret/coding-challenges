(ns aoc2021.day19 (:require [aoc2021.util :as u] [clojure.string :as str] [clojure.set :as set]))
(def rotations
  (for [p [[0 1 2] [0 2 1] [1 0 2] [1 2 0] [2 0 1] [2 1 0]]
        sx [-1 1] sy [-1 1] sz [-1 1]
        :let [inversions (count (for [i (range 3) j (range (inc i) 3) :when (> (p i) (p j))] 1))]
        :when (= 1 (* sx sy sz (if (even? inversions) 1 -1)))] [p [sx sy sz]]))
(defn rotate [point [permutation signs]] (mapv * signs (mapv point permutation)))
(defn align [known points]
  (some (fn [rotation]
          (let [rotated (mapv #(rotate % rotation) points)
                shifts (frequencies (for [a known b rotated] (mapv - a b)))]
            (some (fn [[offset n]]
                    (when (>= n 12)
                      (let [moved (set (map #(mapv + % offset) rotated))]
                        (when (>= (count (set/intersection known moved)) 12) [offset moved])))) shifts))) rotations))
(defn locate [s]
  (let [scanners (mapv (fn [block]
                         (let [[header & rows] (u/lines block) points (mapv u/ints rows)]
                           (when-not (and (re-matches #"--- scanner \d+ ---" header) (seq points)
                                          (every? #(= 3 (count %)) points) (= (count points) (count (set points)))
                                          (every? #(re-matches #"-?\d+,-?\d+,-?\d+" %) rows)) (u/fail "Invalid scanner"))
                           points)) (str/split (str/trim s) #"\n\s*\n"))]
    (loop [known (set (first scanners)) positions [[0 0 0]] remaining (subvec scanners 1)]
      (if (empty? remaining) [known positions]
          (let [found (first (keep-indexed (fn [i points] (when-let [a (align known points)] [i a])) remaining))]
            (when-not found (u/fail "Scanners cannot overlap by twelve beacons"))
            (let [[i [position points]] found]
              (recur (into known points) (conj positions position) (vec (concat (subvec remaining 0 i) (subvec remaining (inc i)))))))))))
(defn solve [s part]
  (let [[points positions] (locate s)]
    (if (= part 1) (count points) (apply max (for [a positions b positions] (reduce + (map #(abs (- %1 %2)) a b)))))))
(defn check []
  (assert (= 24 (count (set (map #(rotate [1 2 3] %) rotations)))))
  (let [points (mapv #(vector % (* % %) (mod (* % % %) 17)) (range 12))
        known (set points) shifted (mapv #(mapv - % [30 -40 100]) points)]
    (assert (= known (second (align known shifted))))
    (doseq [rotation rotations]
      (assert (= known (second (align known (mapv #(rotate % rotation) shifted))))))
    (assert (nil? (align known (mapv (fn [[x y z]] [(- x) y z]) points))))))
