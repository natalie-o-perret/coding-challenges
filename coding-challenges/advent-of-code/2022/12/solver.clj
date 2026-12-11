(require '[clojure.string :as str])
(defn solve [s part]
  (let [rows (str/split-lines (str/trim s))
        cells (into {} (for [y (range (count rows)) x (range (count (rows y)))] [[x y] (get-in rows [y x])]))
        start (first (for [[p c] cells :when (= c \S)] p))
        end (first (for [[p c] cells :when (= c \E)] p))
        height #(int (case (cells %) \S \a \E \z (cells %)))]
    (assert (and start end))
    (loop [queue (conj clojure.lang.PersistentQueue/EMPTY [end 0]) seen #{end}]
      (assert (seq queue) "Unreachable destination")
      (let [[p distance] (peek queue)]
        (if (if (= part 1) (= p start) (= (height p) (int \a))) distance
            (let [next (for [delta [[0 1] [0 -1] [1 0] [-1 0]]
                             :let [q (mapv + p delta)]
                             :when (and (cells q) (not (seen q)) (>= (height q) (dec (height p))))] q)]
              (recur (into (pop queue) (map #(vector % (inc distance)) next)) (into seen next))))))))
