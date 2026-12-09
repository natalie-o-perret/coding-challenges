(require '[clojure.string :as str] '[clojure.set :as set])
(defn neighbours [[x y]] [[(inc x) y] [(dec x) y] [x (inc y)] [x (dec y)]])
(defn solve [source sides]
  (let [rows (str/split-lines source)]
    (assert (and (seq rows) (seq (first rows)) (every? #(= (count %) (count (first rows))) rows)))
    (let [grid (into {} (for [y (range (count rows)) x (range (count (first rows)))] [[x y] (nth (nth rows y) x)]))]
      (loop [unseen (set (keys grid)) total 0]
        (if (empty? unseen) total
            (let [seed (first unseen)
                  region (loop [todo [seed] region #{seed}]
                           (if (empty? todo) region
                               (let [p (peek todo) next (filter #(and (= (grid %) (grid seed)) (not (region %))) (neighbours p))]
                                 (recur (into (pop todo) next) (into region next)))))
                  boundary (if sides
                             (count (for [[x y] region dx [-1 1] dy [-1 1]
                                          :let [a (region [(+ x dx) y]) b (region [x (+ y dy)])]
                                          :when (or (and (not a) (not b)) (and a b (not (region [(+ x dx) (+ y dy)]))))] 1))
                             (count (for [p region q (neighbours p) :when (not (region q))] 1)))]
              (recur (set/difference unseen region) (+ total (* (count region) boundary)))))))))
(assert (= 140 (solve "AAAA\nBBCD\nBBCC\nEEEC" false)))
(assert (= 80 (solve "AAAA\nBBCD\nBBCC\nEEEC" true)))
(assert (= 68 (solve "AAA\nABA\nAAA" true)))
