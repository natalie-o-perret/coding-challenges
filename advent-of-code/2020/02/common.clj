(require '[clojure.string :as str])

(defn solve [text part]
  (reduce + 0
          (for [line (str/split-lines text)]
            (let [m (re-matches #"([0-9]+)-([0-9]+) ([a-z]): ([a-z]+)" line)]
              (assert m "invalid policy")
              (let [[_ a b letter password] m
                    lo (parse-long a) hi (parse-long b) c (first letter)]
                (assert (and lo hi (<= 1 lo hi) (or (= part 1) (<= hi (count password)))) "invalid policy bounds")
                (if (if (= part 1)
                      (<= lo (count (filter #{c} password)) hi)
                      (not= (= c (nth password (dec lo))) (= c (nth password (dec hi))))) 1 0))))))
