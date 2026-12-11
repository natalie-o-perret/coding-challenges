(require '[clojure.string :as str] '[clojure.set :as set])
(defn solve [source ratings]
  (let [rows (str/split-lines source)]
    (assert (and (seq rows) (seq (first rows)) (every? #(and (= (count %) (count (first rows))) (re-matches #"[0-9]+" %)) rows)))
    (let [grid (into {} (for [y (range (count rows)) x (range (count (first rows)))] [[x y] (- (int (nth (nth rows y) x)) 48)]))
          [ends paths] (reduce (fn [[ends paths] h]
                                 (reduce (fn [[ends paths] [[x y :as p] _]]
                                           (let [next (filter #(= (inc h) (grid %)) [[(inc x) y] [(dec x) y] [x (inc y)] [x (dec y)]])]
                                             [(assoc ends p (if (= h 9) #{p} (apply set/union #{} (map ends next))))
                                              (assoc paths p (if (= h 9) 1 (reduce +' 0 (map paths next))))]))
                                         [ends paths] (filter #(= h (val %)) grid))) [{} {}] (range 9 -1 -1))]
      (reduce +' 0 (for [[p h] grid :when (zero? h)] (if ratings (paths p) (count (ends p))))))))
(assert (= 1 (solve "0123456789" false)))
(assert (= 1 (solve "0123456789" true)))
(assert (= 0 (solve "000" false)))
