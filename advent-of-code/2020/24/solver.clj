(require '[clojure.string :as str])

(def directions {"e" [1 0] "w" [-1 0] "ne" [1 -1] "nw" [0 -1] "se" [0 1] "sw" [-1 1]})
(defn tiles [source days]
  (let [lines (str/split-lines source)]
    (when (or (empty? lines) (neg? days)) (throw (ex-info "Expected paths" {})))
    (let [black (reduce (fn [black line]
                          (let [tokens (re-seq #"se|sw|ne|nw|e|w" line)]
                            (when (or (empty? tokens) (not= line (apply str tokens))) (throw (ex-info "Invalid path" {})))
                            (let [tile (reduce #(mapv + %1 (directions %2)) [0 0] tokens)]
                              (if (contains? black tile) (disj black tile) (conj black tile))))) #{} lines)
          advance (fn [black]
                    (let [counts (frequencies (for [tile black d (vals directions)] (mapv + tile d)))]
                      (into #{} (for [[tile n] counts :when (or (= n 2) (and (= n 1) (contains? black tile)))] tile))))]
      (count (nth (iterate advance black) days)))))
(defn solve [source part] (str (tiles source (if (= part 2) 100 0))))
(defn check-self []
  (assert (= 2 (tiles "esew\nnwwswee" 0)))
  (assert (= 0 (tiles "e\ne" 0)))
  (assert (= 1 (tiles "e\nw" 1)))
  (assert (= 0 (tiles "e" 1))))
