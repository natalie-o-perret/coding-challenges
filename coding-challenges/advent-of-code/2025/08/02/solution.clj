(require '[clojure.string :as str])

(defn solve [source]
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
      (letfn [(root [i] (if (= i (aget parent i)) i
                            (let [r (root (aget parent i))] (aset-int parent i r) r)))]
        (loop [edges edges remaining n]
          (let [[_ i j] (first edges)
                a (root i) b (root j)]
            (if (= a b)
              (recur (rest edges) remaining)
              (if (= remaining 2)
                (* (get-in points [i 0]) (get-in points [j 0]))
                (let [[a b] (if (< (aget sizes a) (aget sizes b)) [b a] [a b])]
                  (aset-int parent b a)
                  (aset-int sizes a (+ (aget sizes a) (aget sizes b)))
                  (recur (rest edges) (dec remaining)))))))))))

(assert (= 32 (solve "1,0,0\n2,0,0\n4,0,0\n8,0,0\n")))
(assert (= 35 (solve "1,0,0\n3,0,0\n5,0,0\n7,0,0\n")))
(assert (= -1000000000000000000 (solve "-1000000000,0,0\n1000000000,0,0\n")))
(assert (= 4 (solve "1,0,0\n4,100,100\n8,0,0\n12,100,100\n")))
(println "Clojure:" (str (solve (slurp "../input.txt"))))
