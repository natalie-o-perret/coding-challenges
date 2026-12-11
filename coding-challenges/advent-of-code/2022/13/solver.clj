(require '[clojure.string :as str] '[clojure.edn :as edn])
(defn packet-compare [a b]
  (if (and (integer? a) (integer? b)) (compare a b)
      (loop [a (seq (if (integer? a) [a] a)) b (seq (if (integer? b) [b] b))]
        (cond (nil? a) (if (nil? b) 0 -1)
              (nil? b) 1
              :else (let [c (packet-compare (first a) (first b))]
                      (if (zero? c) (recur (next a) (next b)) c))))))
(defn solve [s part]
  (let [packets (mapv #(do (assert (re-matches #"[\d,\[\]\s]+" %)) (edn/read-string %)) (remove str/blank? (str/split-lines s)))]
    (if (= part 1)
      (reduce + (keep-indexed #(when (neg? (apply packet-compare %2)) (inc %1)) (partition 2 packets)))
      (let [tagged (concat (map #(vector % nil) packets) [[[[2]] :a] [[[6]] :b]])
            ordered (sort #(packet-compare (first %1) (first %2)) tagged)]
        (reduce * (keep-indexed #(when (second %2) (inc %1)) ordered))))))
