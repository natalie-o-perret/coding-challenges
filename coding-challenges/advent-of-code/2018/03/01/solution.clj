(require '[clojure.string :as str])

(defn solve [source]
  (let [claims (mapv (fn [line]
                       (let [m (re-matches #"\s*#([0-9]+) @ ([0-9]+),([0-9]+): ([0-9]+)x([0-9]+)\s*" line)]
                         (assert m "invalid claim")
                         (let [[id x y w h] (map bigint (rest m))]
                           (assert (and (pos? w) (pos? h)) "empty claim")
                           [id x y (+' x w) (+' y h)])))
                     (remove str/blank? (str/split-lines source)))
        _ (assert (= (count claims) (count (set (map first claims)))) "duplicate claim")
        xs (vec (sort (set (mapcat (fn [[_ x _ r _]] [x r]) claims))))
        ys (vec (sort (set (mapcat (fn [[_ _ y _ b]] [y b]) claims))))
        xi (zipmap xs (range)) yi (zipmap ys (range))
        ny (count ys) nx (count xs)
        grid (long-array (* nx ny))]
    (doseq [[_ x y r b] claims
            [a c delta] [[(xi x) (yi y) 1] [(xi r) (yi y) -1] [(xi x) (yi b) -1] [(xi r) (yi b) 1]]]
      (let [i (+ (* a ny) c)] (aset-long grid i (+ (aget grid i) delta))))
    (reduce +' 0N
            (for [x (range nx) y (range ny)]
              (let [i (+ (* x ny) y)
                    value (+ (aget grid i) (if (pos? x) (aget grid (- i ny)) 0)
                             (if (pos? y) (aget grid (dec i)) 0)
                             (- (if (and (pos? x) (pos? y)) (aget grid (- i ny 1)) 0)))]
                (aset-long grid i value)
                (if (and (< (inc x) nx) (< (inc y) ny) (> value 1))
                  (*' (-' (xs (inc x)) (xs x)) (-' (ys (inc y)) (ys y))) 0))))))

(assert (= 4 (solve "#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2")))
(assert (= 0 (solve "#1 @ 0,0: 2x2\n#2 @ 2,0: 2x2")))
(assert (= 2000000000 (solve "#1 @ 0,0: 1000000000x2\n#2 @ 0,0: 1000000000x2")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
