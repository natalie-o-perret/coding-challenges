(require '[clojure.string :as str])

(defn solve [text part]
  (let [ids (mapv (fn [line]
                    (assert (re-matches #"[FB]{7}[LR]{3}" line) "invalid boarding pass")
                    (reduce (fn [n c] (+ (* n 2) (if (#{\B \R} c) 1 0))) 0 line)) (str/split-lines text))
        seats (set ids)]
    (assert (and (seq ids) (= (count ids) (count seats))) "empty or duplicate seats")
    (if (= part 1) (apply max ids)
        (let [missing (filter #(and (not (seats %)) (seats (dec %)) (seats (inc %))) (range (inc (apply min ids)) (apply max ids)))]
          (assert (= 1 (count missing)) "expected one missing seat")
          (first missing)))))
