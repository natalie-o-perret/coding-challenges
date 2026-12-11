(require '[clojure.string :as str])

(defn solve [source]
  (let [values (mapv #(do (assert (re-matches #"[+-]?[0-9]+" %) "invalid frequency") (bigint %))
                     (remove str/blank? (str/split source #"\s+")))
        _ (assert (seq values) "empty frequency list")
        prefixes (vec (butlast (reductions +' 0N values)))
        total (reduce +' values)]
    (if (zero? total)
      (loop [remaining values frequency 0N seen #{0N}]
        (let [frequency (+' frequency (first remaining))]
          (if (seen frequency) frequency (recur (rest remaining) frequency (conj seen frequency)))))
      (let [direction (if (pos? total) 1 -1)
            step (abs total)
            ;; Only neighbouring prefix levels in a residue can give the earliest repeat.
            rows (sort (map-indexed (fn [i p] (let [v (*' direction p)] [(mod v step) v i])) prefixes))]
        (second
         (second
          (reduce (fn [[previous best] [residue value index :as row]]
                    (if (and previous (= residue (first previous)))
                      (let [[_ old first-index] previous
                            time (if (= old value) index (+' (*' (quot (-' value old) step) (count values)) first-index))
                            candidate [time (*' direction value)]]
                        [(if (= old value) previous row) (if (or (nil? best) (< time (first best))) candidate best)])
                      [row best]))
                  [nil nil] rows)))))))

(assert (= 2 (solve "+1\n-2\n+3\n+1")))
(assert (= 10 (solve "+3\n+3\n+4\n-2\n-4")))
(assert (= -10 (solve "-3\n-3\n-4\n+2\n+4")))
(assert (= 0 (solve "+1\n-1")))
(assert (= 1000000000 (solve "+1000000000\n-999999999")))
(assert (= -1000000000 (solve "-1000000000\n+999999999")))
(assert (nil? (solve "+1")))
(let [answer (solve (slurp "../input.txt"))]
  (assert (some? answer) "frequency never repeats")
  (println (str "Clojure: " answer)))
