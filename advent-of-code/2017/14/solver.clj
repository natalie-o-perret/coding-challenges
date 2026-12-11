(ns solver (:require [clojure.string :as str]))
(load-file "../../common/knot.clj")
(defn region-count [cells]
  (loop [remaining (set cells) groups 0]
    (if (empty? remaining) groups
        (let [left (loop [pending [(first remaining)] remaining (disj remaining (first remaining))]
                     (if-let [n (peek pending)]
                       (let [neighbours (cond-> [(- n 128) (+ n 128)]
                                          (pos? (mod n 128)) (conj (dec n))
                                          (< (mod n 128) 127) (conj (inc n)))
                             found (filter remaining neighbours)]
                         (recur (into (pop pending) found) (reduce disj remaining found))) remaining))]
          (recur left (inc groups))))))
(defn solve [source part]
  (let [key (str/replace source #"[\r\n]+$" "")
        _ (assert (and (seq key) (not (re-find #"[\r\n]" key))))
        cells (for [y (range 128)
                    [i byte] (map-indexed vector (aoc2017.knot/knot-hash (str key "-" y)))
                    bit (range 8) :when (not (zero? (bit-and byte (bit-shift-right 128 bit))))]
                (+ (* y 128) (* i 8) bit))]
    (if (= part 1) (count cells) (region-count cells))))
