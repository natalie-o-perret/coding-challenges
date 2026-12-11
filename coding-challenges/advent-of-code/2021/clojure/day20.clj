(ns aoc2021.day20 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn solve [s steps]
  (let [[algorithm image & more] (str/split (str/trim s) #"\n\s*\n")
        _ (when-not (and (= 512 (count algorithm)) (every? #{\. \#} algorithm) image (empty? more)) (u/fail "Invalid enhancement algorithm"))
        rows (u/grid image #{\. \#}) initial (set (for [y (range (count rows)) x (range (count (first rows))) :when (= \# (get-in rows [y x]))] [x y]))]
    (loop [pixels initial background false n steps]
      (if (zero? n)
        (if background (u/fail "Infinite lit pixel count") (count pixels))
        (let [next-background (= \# (nth algorithm (if background 511 0)))
              candidates (set (for [[x y] pixels dx [-1 0 1] dy [-1 0 1]] [(+ x dx) (+ y dy)]))
              next-pixels (set (for [[x y :as p] candidates
                                     :let [index (reduce #(+ (* 2 %1) %2) 0
                                                         (for [dy [-1 0 1] dx [-1 0 1]]
                                                           (if (not= background (contains? pixels [(+ x dx) (+ y dy)])) 1 0)))]
                                     :when (not= next-background (= \# (nth algorithm index)))] p))]
          (recur next-pixels next-background (dec n)))))))
(defn check []
  (let [identity (apply str (for [i (range 512)] (if (bit-test i 4) \# \.)))
        toggling (str "#" (apply str (repeat 511 \.)))]
    (assert (= 2 (solve (str identity "\n\n#.#") 50)))
    (assert (= 0 (solve (str toggling "\n\n.") 2)))
    (assert (try (solve (str toggling "\n\n.") 1) false (catch clojure.lang.ExceptionInfo _ true)))
    (assert (try (solve (str (apply str (repeat 512 \#)) "\n\n.") 2) false (catch clojure.lang.ExceptionInfo _ true)))))
