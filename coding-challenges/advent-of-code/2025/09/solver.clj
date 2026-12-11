(ns movie-theater (:require [clojure.string :as str]))

(def sample "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3")
(def notch "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4")
(def thin "0,0\n3,0\n3,3\n2,3\n2,1\n1,1\n1,3\n0,3")
(def neck "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10")
(defn require! [ok message] (when-not ok (throw (ex-info message {}))))
(defn axis [values]
  (let [values (sort (distinct values))]
    (conj (reduce (fn [xs v] (conj (if (> v (inc (peek xs))) (conj xs (inc (peek xs))) xs) v))
                  [(dec (first values))] values)
          (inc (last values)))))
(defn outside-prefix [points]
  (let [n (count points) edges (mapv (fn [i] [(points i) (points (mod (inc i) n))]) (range n))]
    (require! (>= n 4) "expected polygon")
    (doseq [i (range n)]
      (let [[[x y] [xx yy]] (edges i)]
        (require! (or (= x xx) (= y yy)) "nonorthogonal edge")
        (doseq [j (range i)]
          (let [[[a b] [aa bb]] (edges j)
                l (max (min x xx) (min a aa)) r (min (max x xx) (max a aa))
                t (max (min y yy) (min b bb)) bottom (min (max y yy) (max b bb))
                adjacent (or (= i (inc j)) (and (zero? j) (= i (dec n))))]
            (require! (or (> l r) (> t bottom) (and adjacent (= l r) (= t bottom))) "self intersection")))))
    (let [xs (axis (map first points)) ys (axis (map second points)) w (count xs) h (count ys)
          xi (zipmap xs (range)) yi (zipmap ys (range))
          _ (require! (<= (* w h) 4000000) "compressed grid bound")
          grid (byte-array (* w h)) stride (inc w)
          prefix (int-array (* (inc h) stride))]
      (doseq [[[x y] [xx yy]] edges
              row (range (min (yi y) (yi yy)) (inc (max (yi y) (yi yy))))
              col (range (min (xi x) (xi xx)) (inc (max (xi x) (xi xx))))]
        (aset-byte grid (+ (* row w) col) (byte 1)))
      ;; Continuous exterior necks can lie between adjacent integer columns.
      (doseq [row (range h)
              :let [y (nth ys row)
                    crossings (sort (for [[[x top] [xx bottom]] edges
                                          :when (and (= x xx) (<= (min top bottom) y) (< y (max top bottom)))]
                                      (xi x)))
                    _ (require! (even? (count crossings)) "odd scanline crossings")]
              [left right] (partition 2 crossings)
              col (range left (inc right))]
        (aset-byte grid (+ (* row w) col) (byte 1)))
      (doseq [y (range h) x (range w)]
        (aset-int prefix (+ (* (inc y) stride) (inc x))
                  (+ (if (zero? (aget grid (+ (* y w) x))) 1 0)
                     (aget prefix (+ (* y stride) (inc x)))
                     (aget prefix (+ (* (inc y) stride) x))
                     (- (aget prefix (+ (* y stride) x))))))
      (fn [[x y] [xx yy]]
        (let [l (min (xi x) (xi xx)) r (max (xi x) (xi xx)) t (min (yi y) (yi yy)) b (max (yi y) (yi yy))]
          (zero? (+ (aget prefix (+ (* (inc b) stride) (inc r)))
                    (- (aget prefix (+ (* t stride) (inc r))))
                    (- (aget prefix (+ (* (inc b) stride) l)))
                    (aget prefix (+ (* t stride) l)))))))))
(defn solve [source filled]
  (let [points (mapv (fn [line]
                       (require! (re-matches #"[0-9]+,[0-9]+" line) "expected x,y")
                       (let [p (mapv #(Long/parseLong %) (str/split line #","))]
                         (require! (every? #(<= % 1000000000) p) "coordinate bound") p))
                     (str/split-lines (str/trim source)))
        n (count points)
        _ (require! (and (<= 2 n 2000) (= n (count (distinct points)))) "red tile count or duplicates")
        valid (if filled (outside-prefix points) (constantly true))]
    (reduce (fn [best [a b]]
              (let [[x y] a [xx yy] b area (* (inc (abs (- x xx))) (inc (abs (- y yy))))]
                (if (and (> area best) (valid a b)) area best)))
            0 (for [i (range n) j (range i)] [(points i) (points j)]))))
(defn self-test []
  (assert (= [50 24] [(solve sample false) (solve sample true)]))
  (assert (= [25 10] [(solve notch false) (solve notch true)]))
  (assert (= 16 (solve thin true)))
  (assert (= [121 42] [(solve neck false) (solve neck true)]))
  (assert (= 1000000002000000001 (solve "0,0\n1000000000,0\n1000000000,1000000000\n0,1000000000" true))))
