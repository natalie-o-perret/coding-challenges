(require '[clojure.string :as str])

(defn solve [source part]

  (let [tokens (str/split (str/trim source) #",")
        steps (mapcat (fn [[d n]] (repeat n d))
                      (rest (reductions (fn [[d _] raw]
                                          (let [t (str/trim raw)]
                                            (assert (re-matches #"[LR][0-9]+" t))
                                            [(mod (+ d (if (= (first t) \R) 1 -1)) 4) (parse-long (subs t 1))])) [0 0] tokens)))
        positions (reductions (fn [[x y] d] (let [[dx dy] (nth [[0 1] [1 0] [0 -1] [-1 0]] d)] [(+ x dx) (+ y dy)])) [0 0] steps)
        p (if (= part 1) (last positions)
              (loop [seen #{} ps positions] (assert (seq ps) "no repeated location") (if (seen (first ps)) (first ps) (recur (conj seen (first ps)) (rest ps)))))]
    (str (reduce + (map abs p)))))

(assert (= (solve "R8, R4, R4, R8" 1) (nth ["8" "4"] (dec 1))))
(println (str "Clojure: " (solve (slurp "../input.txt") 1)))
