(require '[clojure.string :as str] '[clojure.set :as set])
(defn solve [s part]
  (reduce + (for [group (if (= part 1)
                          (map #(split-at (quot (count %) 2) %) (str/split-lines (str/trim s)))
                          (partition 3 (str/split-lines (str/trim s))))
                  :let [common (apply set/intersection (map set group))
                        _ (assert (= 1 (count common)))
                        c (int (first common))]]
              (if (<= (int \a) c (int \z)) (- c 96) (- c 38)))))
