(require '[clojure.string :as str])

(defn solve [source]
  (let [profiles
        (mapv (fn [block]
                (let [rows (str/split-lines block)
                      _ (assert (and (= 7 (count rows)) (every? #(and (= 5 (count %)) (every? #{\# \.} %)) rows)))
                      lock (and (= "#####" (first rows)) (= "....." (last rows)))
                      key (and (= "....." (first rows)) (= "#####" (last rows)))]
                  (assert (or lock key))
                  [lock (mapv (fn [x]
                                (let [cells (map #(nth % x) (if lock rows (reverse rows)))
                                      height (count (take-while #{\#} cells))]
                                  (assert (not-any? #{\#} (drop height cells)))
                                  (dec height))) (range 5))]))
              (str/split (str/trim (str/replace source "\r" "")) #"\n\n"))
        locks (map second (filter first profiles))
        keys (map second (remove first profiles))]
    (count (for [lock locks, key keys :when (every? #(<= % 5) (map + lock key))] true))))

(assert (= 1 (solve "#####\n.....\n.....\n.....\n.....\n.....\n.....\n\n.....\n.....\n.....\n.....\n.....\n.....\n#####")))
(assert (= 0 (solve "#####\n#####\n#####\n#####\n#####\n#####\n.....\n\n.....\n.....\n.....\n.....\n.....\n#####\n#####")))
(println "Clojure:" (solve (slurp "../input.txt")))
