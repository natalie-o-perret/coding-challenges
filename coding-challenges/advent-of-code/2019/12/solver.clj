(ns aoc2019.day12 (:require [clojure.string :as str]))

(defn parse [text]
  (let [moons (mapv (fn [line]
                      (let [m (re-matches #"<x=(-?\d+), y=(-?\d+), z=(-?\d+)>" (str/trim line))]
                        (when-not m (throw (ex-info "Invalid moon" {})))
                        (mapv parse-long (rest m))))
                    (remove str/blank? (str/split-lines text)))]
    (assert (seq moons) "No moons")
    moons))

(defn axis-step [[p v]]
  (let [v (mapv (fn [x velocity] (+ velocity (reduce + (map #(compare % x) p)))) p v)]
    [(mapv + p v) v]))

(defn energy [moons steps]
  (assert (not (neg? steps)))
  (let [axes (mapv (fn [k] (nth (iterate axis-step [(mapv #(nth % k) moons) (vec (repeat (count moons) 0))]) steps)) (range 3))]
    (reduce + (for [m (range (count moons))]
                (* (reduce + (map #(abs (get-in % [0 m])) axes))
                   (reduce + (map #(abs (get-in % [1 m])) axes)))))))

(defn gcd [a b] (if (zero? b) a (recur b (mod a b))))
(defn period [moons]
  (reduce (fn [result k]
            (let [initial [(mapv #(nth % k) moons) (vec (repeat (count moons) 0))]
                  n (loop [state (axis-step initial) n 1N]
                      (if (= state initial) n (recur (axis-step state) (inc n))))]
              (*' (quot result (gcd result n)) n))) 1N (range 3)))

(defn solve [text part] ((if (= part 1) #(energy % 1000) period) (parse text)))
(defn self-test []
  (let [p (parse "<x=-1, y=0, z=2>\n<x=2, y=-10, z=-7>\n<x=4, y=-8, z=8>\n<x=3, y=5, z=-1>")]
    (assert (= 179 (energy p 10)))
    (assert (= 2772 (period p)))
    (assert (= 1 (period [[0 0 0]])))))
