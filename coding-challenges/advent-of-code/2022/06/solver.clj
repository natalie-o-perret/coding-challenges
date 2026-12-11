(require '[clojure.string :as str])
(defn solve [s part]
  (let [n (if (= part 1) 4 14)
        marker (first (keep-indexed #(when (= n (count (set %2))) (+ n %1)) (partition n 1 (str/trim s))))]
    (assert marker "No marker")
    marker))
