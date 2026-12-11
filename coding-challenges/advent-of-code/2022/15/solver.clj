(require '[clojure.string :as str])
(defn sensors [s]
  (mapv (fn [line] (let [[x y a b] (map parse-long (re-seq #"-?\d+" line))] [x y (+ (abs (- x a)) (abs (- y b))) a b])) (str/split-lines (str/trim s))))
(defn merge-ranges [ranges]
  (reduce (fn [out [a b]]
            (if (and (seq out) (<= a (inc (second (peek out)))))
              (conj (pop out) [(first (peek out)) (max b (second (peek out)))])
              (conj out [a b]))) [] (sort ranges)))
(defn coverage [ss row bound]
  (merge-ranges (keep (fn [[x y radius]]
                        (let [reach (- radius (abs (- y row)))
                              a (if bound (max 0 (- x reach)) (- x reach))
                              b (if bound (min bound (+ x reach)) (+ x reach))]
                          (when (and (>= reach 0) (<= a b)) [a b]))) ss)))
(defn solve-sensors [s part row bound]
  (let [ss (sensors s)]
    (if (= part 1)
      (let [ranges (coverage ss row nil)]
        (- (reduce + (map (fn [[a b]] (inc (- b a))) ranges))
           (count (set (for [[_ _ _ a b] ss :when (and (= b row) (some (fn [[l r]] (<= l a r)) ranges))] a)))))
      (loop [y 0 found nil]
        (if (> y bound) (do (assert found "No uncovered position") (+ (*' (first found) 4000000) (second found)))
            (let [ranges (coverage ss y bound)
                  gaps (loop [x 0 rs ranges out []]
                         (if-let [[a b] (first rs)]
                           (recur (inc b) (rest rs) (if (< x a) (conj out [x (dec a)]) out))
                           (if (<= x bound) (conj out [x bound]) out)))]
              (assert (and (<= (count gaps) 1) (every? #(apply = %) gaps) (not (and found (seq gaps)))) "Non-unique uncovered position")
              (recur (inc y) (if (seq gaps) [(ffirst gaps) y] found))))))))
(defn solve [s part] (solve-sensors s part 2000000 4000000))
