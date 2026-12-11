(require '[clojure.string :as str])
(defn after-zero [step count]
  (assert (and (>= step 0) (>= count 0)))
  (loop [position 0 answer 0 value 1]
    (if (> value count) answer
        (let [p (inc (mod (+ position (mod step value)) value))]
          (recur p (if (= p 1) value answer) (inc value))))))
(assert (= 9 (after-zero 3 9)))
(assert (= 1 (after-zero 0 9)))
(println "Clojure:" (after-zero (parse-long (str/trim (slurp "../input.txt"))) 50000000))
