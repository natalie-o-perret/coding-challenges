(require '[clojure.string :as str])
(defn spinlock [step count]
  (assert (and (>= step 0) (>= count 0)))
  (loop [buffer [0] position 0 value 1]
    (if (> value count)
      (buffer (mod (inc position) (clojure.core/count buffer)))
      (let [p (inc (mod (+ position (mod step (clojure.core/count buffer))) (clojure.core/count buffer)))]
        (recur (into (conj (subvec buffer 0 p) value) (subvec buffer p)) p (inc value))))))
(assert (= 638 (spinlock 3 2017)))
(assert (= 0 (spinlock 0 3)))
(println "Clojure:" (spinlock (parse-long (str/trim (slurp "../input.txt"))) 2017))
