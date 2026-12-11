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
        overlaps (set (mapcat identity (for [i (range (count claims)) j (range i)
                                             :let [[id x y r b] (claims i) [other ox oy oright obottom] (claims j)]
                                             :when (and (< x oright) (< ox r) (< y obottom) (< oy b))]
                                         [id other])))
        intact (remove #(overlaps (first %)) claims)]
    (assert (= 1 (count intact)) "expected exactly one intact claim")
    (ffirst intact)))

(assert (= 3 (solve "#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2")))
(assert (= 42 (solve "#42 @ 999999999,0: 2x2")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
