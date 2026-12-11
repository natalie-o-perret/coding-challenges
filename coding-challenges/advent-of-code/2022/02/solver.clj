(require '[clojure.string :as str])
(defn solve [s part]
  (reduce + (for [line (str/split-lines (str/trim s))
                  :let [[a b] (str/split line #" ")
                        opponent ({"A" 0 "B" 1 "C" 2} a)
                        code ({"X" 0 "Y" 1 "Z" 2} b)
                        _ (assert (and opponent code))
                        mine (if (= part 1) code (mod (+ opponent code -1) 3))]]
              (+ (inc mine) (case (mod (- mine opponent) 3) 0 3 1 6 2 0)))))
