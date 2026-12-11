(require '[clojure.string :as s])
(defn solve [text radius saving]
  (let [rows (s/split-lines (s/trim text)) w (count (first rows))]
    (assert (and (seq rows) (every? #(= w (count %)) rows)))
    (assert (every? #(contains? #{\# \. \S \E} %) (apply str rows)))
    (let [cells (into {} (for [y (range (count rows)) x (range w) :let [c (nth (nth rows y) x)] :when (not= c \#)] [[x y] c]))
          endpoint (fn [c] (let [points (for [[p v] cells :when (= c v)] p)] (assert (= 1 (count points))) (first points)))
          distances (fn [start]
                      (loop [q (conj clojure.lang.PersistentQueue/EMPTY start) d {start 0}]
                        (if (empty? q) d
                            (let [[x y :as p] (peek q)
                                  next (filter #(and (contains? cells %) (not (contains? d %))) [[(inc x) y] [(dec x) y] [x (inc y)] [x (dec y)]])]
                              (recur (into (pop q) next) (into d (map #(vector % (inc (d p))) next)))))))
          start (endpoint \S) end (endpoint \E) ds (distances start) de (distances end) baseline (ds end)]
      (assert baseline "No route")
      (count (for [[[x y] d] ds dx (range (- radius) (inc radius)) dy (range (- (abs dx) radius) (inc (- radius (abs dx))))
                   :let [e (de [(+ x dx) (+ y dy)])]
                   :when (and e (not= [dx dy] [0 0]) (>= (- baseline d (abs dx) (abs dy) e) saving))] 1)))))
