(require '[clojure.string :as str])
(defn solve [s part]
  (let [values (mapv #(*' (parse-long %) (if (= part 1) 1 811589153)) (str/split-lines (str/trim s)))
        n (count values) _ (assert (> n 1))
        mixed (reduce (fn [order id]
                        (let [position (.indexOf ^java.util.List order id)
                              remaining (into (subvec order 0 position) (subvec order (inc position)))
                              target (int (mod (+ position (values id)) (dec n)))]
                          (into (conj (subvec remaining 0 target) id) (subvec remaining target))))
                      (vec (range n)) (apply concat (repeat (if (= part 1) 1 10) (range n))))
        zeros (keep-indexed #(when (zero? %2) %1) values)
        _ (assert (= 1 (count zeros)) "Expected one zero")
        zero-position (.indexOf ^java.util.List mixed (first zeros))]
    (reduce +' (map #(values (mixed (mod (+ zero-position %) n))) [1000 2000 3000]))))
