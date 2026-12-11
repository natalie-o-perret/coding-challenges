(ns solver (:require [clojure.string :as str]))
(defn gcd [a b] (if (zero? b) a (recur b (mod a b))))
(defn solve [source part]
  (let [layers (mapv (fn [line]
                       (let [[d r :as fields] (mapv parse-long (str/split line #": " -1))]
                         (assert (and (= 2 (count fields)) d r (>= d 0) (pos? r)))
                         [d (* 2 (dec r)) r])) (str/split-lines (str/trim source)))]
    (if (= part 1)
      (reduce + (for [[d p r] layers :when (or (zero? p) (zero? (mod d p)))] (* d r)))
      (if (some #(zero? (second %)) layers) -1
          (let [period (reduce (fn [a [_ p]] (*' (quot a (gcd a p)) p)) 1 layers)]
            (loop [delay 0]
              (cond (= delay period) -1
                    (some (fn [[d p]] (zero? (mod (+ delay d) p))) layers) (recur (inc delay))
                    :else delay)))))))
