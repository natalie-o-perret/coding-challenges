(require '[clojure.string :as str])

(defn solve [source limit]
  (let [points (mapv (fn [line]
                       (when-not (re-matches #"-?[0-9]+,-?[0-9]+,-?[0-9]+" line)
                         (throw (ex-info "invalid coordinates" {})))
                       (let [point (mapv bigint (str/split line #","))]
                         (when (some #(> (abs %) 1000000000) point)
                           (throw (ex-info "coordinate exceeds 10^9" {})))
                         point)) (str/split-lines source))
        n (count points)]
    ;; shortcut: quadratic edge storage, replace all-pairs sorting above 3000 boxes
    (when (or (< n 2) (> n 3000))
      (throw (ex-info "expected 2..3000 boxes" {})))
    (let [edges (sort (for [i (range n) j (range (inc i) n)]
                        [(reduce + (map (fn [a b] (let [d (- a b)] (* d d))) (points i) (points j))) i j]))
          parent (int-array (range n))
          sizes (int-array (repeat n 1))]
      (when (or (neg? limit) (> limit (count edges))) (throw (ex-info "not enough pairs" {})))
      (letfn [(root [i] (if (= i (aget parent i)) i
                            (let [r (root (aget parent i))] (aset-int parent i r) r)))]
        (doseq [[_ i j] (take limit edges)]
          (let [a (root i) b (root j)]
            (when (not= a b)
              (let [[a b] (if (< (aget sizes a) (aget sizes b)) [b a] [a b])]
                (aset-int parent b a)
                (aset-int sizes a (+ (aget sizes a) (aget sizes b)))))))
        (reduce * 1N (take 3 (sort > (for [i (range n) :when (= i (aget parent i))] (aget sizes i)))))))))

(assert (= 3 (solve "1,0,0\n2,0,0\n4,0,0\n8,0,0\n" 3)))
(assert (= 3 (solve "1,0,0\n3,0,0\n5,0,0\n7,0,0\n" 2)))
(assert (= 4 (solve "1,0,0\n4,100,100\n8,0,0\n12,100,100\n" 2)))
(assert (= 4 (solve "-999999998,0,0\n1,0,0\n1000000000,0,0\n1,1,0\n" 3)))
(println "Clojure:" (str (solve (slurp "../input.txt") 1000)))
