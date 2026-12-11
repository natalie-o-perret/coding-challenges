(require '[clojure.string :as str])

(defn best-square [serial maximum]
  (when (neg? serial) (throw (ex-info "Serial must be nonnegative" {})))
  (let [sat (int-array (* 301 301))]
    (doseq [y (range 1 301) x (range 1 301)]
      (let [rack (+ x 10) i (+ (* y 301) x)
            power (- (mod (quot (* (+ (* rack y) serial) rack) 100) 10) 5)]
        (aset-int sat i (+ power (aget sat (- i 301)) (aget sat (dec i)) (- (aget sat (- i 302)))))))
    (loop [size (if (= maximum 3) 3 1) y size x size best Long/MIN_VALUE answer nil]
      (cond
        (> size maximum) answer
        (> y 300) (recur (inc size) (inc size) (inc size) best answer)
        (> x 300) (recur size (inc y) size best answer)
        :else (let [i (+ (* y 301) x)
                    power (+ (aget sat i) (- (aget sat (- i (* size 301))))
                             (- (aget sat (- i size))) (aget sat (- i (* size 302))))]
                (if (> power best)
                  (recur size y (inc x) power [(inc (- x size)) (inc (- y size)) size])
                  (recur size y (inc x) best answer)))))))

(defn solve [source]
  (str/join "," (best-square (Long/parseLong (str/trim source)) 300)))
(assert (= [33 45 3] (best-square 18 3)))
(assert (= "90,269,16" (solve "18")))
(assert (= "232,251,12" (solve "42")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
