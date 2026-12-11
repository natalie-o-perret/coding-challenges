(require '[clojure.string :as str])
(defn words [s] (re-seq #"\S+" s))
(defn solve [source part]
  (let [initial (mapv parse-long (words source))]
    (assert (and (seq initial) (every? #(>= % 0) initial)))
    (loop [banks initial seen {} steps 0]
      (if-let [first-step (get seen banks)] (str (if (= part 1) steps (- steps first-step)))
              (let [n (count banks) largest (apply max banks) index (.indexOf banks largest)
                    emptied (assoc banks index 0) base (mapv #(+ % (quot largest n)) emptied)
                    next-banks (reduce #(update %1 (mod (+ index %2) n) inc) base (range 1 (inc (mod largest n))))]
                (recur next-banks (assoc seen banks steps) (inc steps)))))))
(assert (= "1" (solve "0" 2)))
(assert (= "2" (solve "1 1" 2)))
(assert (= "4" (solve "0 2 7 0" 2)))
(println "Clojure:" (solve (slurp "../input.txt") 2))
