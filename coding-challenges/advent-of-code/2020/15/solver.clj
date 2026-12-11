(ns solver (:require [clojure.string :as str]))
(defn solve [source turn]
  (assert (and (pos? turn) (< turn Integer/MAX_VALUE)))
  (let [start (mapv (fn [s] (assert (re-matches #"[0-9]+" s)) (let [n (Integer/parseInt s)] (assert (< n Integer/MAX_VALUE)) n)) (str/split (str/trim source) #"," -1))]
    (if (<= turn (count start)) (start (dec turn))
        (let [last (int-array turn) overflow (java.util.HashMap.)]
          (doseq [[i n] (map-indexed vector (pop start))] (if (< n turn) (aset-int last n (inc i)) (.put overflow n (inc i))))
          (loop [i (long (count start)) n (long (peek start))]
            (if (= i turn) n
                (let [previous (long (if (< n turn) (aget last n) (or (.get overflow (int n)) 0)))]
                  (if (< n turn) (aset-int last n (int i)) (.put overflow (int n) (int i)))
                  (recur (inc i) (if (zero? previous) 0 (- i previous))))))))))
(assert (= 436 (solve "0,3,6" 2020)))
(assert (= 1 (solve "1,3,2" 2020)))
(assert (= 2 (solve "1,2,1" 4)))
(assert (= 0 (solve "99999,0" 3)))
