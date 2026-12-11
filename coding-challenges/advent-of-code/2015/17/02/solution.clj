(require '[clojure.string :as str])

(defn solve [source target]
  (let [capacities (mapv #(Long/parseLong (str/trim %)) (remove str/blank? (str/split-lines source)))]
    (when (or (neg? target) (some neg? capacities))
      (throw (ex-info "Capacities and target must be nonnegative" {})))
    (let [counts (reduce (fn [states capacity]
                           (reduce-kv (fn [next [total used] amount]
                                        (if (<= (+ total capacity) target)
                                          (update next [(+ total capacity) (inc used)] (fnil + 0) amount)
                                          next))
                                      states states))
                         {[0 0] 1} capacities)
          ways (map #(get counts [target %] 0) (range (inc (count capacities))))]
      [(reduce + ways) (or (first (filter pos? ways)) 0)])))

(assert (= [4 3] (solve "20\n15\n10\n5\n5" 25)))
(assert (= [4 1] (solve "100\n50\n50\n75\n75\n150" 150)))
(assert (= [2 2] (solve "5\n5" 5)))
(assert (= [0 0] (solve "5" 6)))
(assert (= [1 1] (solve "" 0)))
(assert (= [2 1] (solve "0" 0)))

(println (str "Clojure: " (second (solve (slurp "../input.txt") 150))))
