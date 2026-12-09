(require '[clojure.string :as str])
(import '[java.math BigInteger])

(defn orientations [cells]
  (set (for [flip [1 -1]
             shape (take 4 (iterate (fn [shape] (mapv (fn [[x y]] [(- y) x]) shape))
                                    (mapv (fn [[x y]] [x (* flip y)]) cells)))
             :let [left (apply min (map first shape))
                   top (apply min (map second shape))]]
         (vec (sort (map (fn [[x y]] [(- x left) (- y top)]) shape))))))

(defn fits [shapes width height counts]
  (when (or (not (pos? width)) (not (pos? height)) (not= (count counts) (count shapes)) (some neg? counts))
    (throw (ex-info "invalid region" {})))
  ;; Keep the search frontier on the shorter side.
  (let [[width height] [(min width height) (max width height)]
        size (Math/multiplyExact (long width) (long height))
        area (reduce +' (map #(*' (count %1) %2) shapes counts))
        side (inc (apply max (mapcat #(map (fn [[x y]] (max x y)) %) shapes)))
        pieces (reduce + counts)]
    (cond
      (> area size) false
      (<= pieces (*' (quot width side) (quot height side))) true
      :else
      (let [placements
            (mapv (fn [index shape]
                    (if (zero? (counts index)) #{}
                        (set (for [variant (orientations shape)
                                   :let [w (inc (apply max (map first variant)))
                                         h (inc (apply max (map second variant)))]
                                   y (range (inc (- height h)))
                                   x (range (inc (- width w)))]
                               (reduce (fn [^BigInteger mask [dx dy]]
                                         (.setBit mask (int (+ (* (+ y dy) width) x dx))))
                                       BigInteger/ZERO variant)))))
                  (range) shapes)
            by-cell (reduce (fn [table [index ^BigInteger mask]]
                              (reduce (fn [table cell]
                                        (if (.testBit mask (int cell))
                                          (update table cell conj [index mask]) table))
                                      table (range size)))
                            (vec (repeat size []))
                            (for [[index masks] (map-indexed vector placements) mask (sort masks)] [index mask]))
            failed (atom #{})]
        (if (some true? (map #(and (pos? %1) (empty? %2)) counts placements))
          false
          (letfn [(pack [^BigInteger blocked remaining slack pieces]
                    (if (zero? pieces) true
                        (let [key [blocked remaining]]
                          (if (contains? @failed key) false
                              (let [cell (first (remove #(.testBit blocked (int %)) (range size)))
                                    answer
                                    (and cell
                                         (or (some (fn [[index ^BigInteger mask]]
                                                     (and (pos? (remaining index))
                                                          (= BigInteger/ZERO (.and blocked mask))
                                                          (pack (.or blocked mask) (update remaining index dec) slack (dec pieces))))
                                                   (by-cell cell))
                                             (and (pos? slack) (pack (.setBit blocked (int cell)) remaining (dec slack) pieces))))]
                                (when-not answer (swap! failed conj key))
                                (boolean answer))))))]
            (pack BigInteger/ZERO counts (- size area) pieces)))))))

(defn solve [source]
  (let [[shapes regions]
        (reduce (fn [[shapes regions] block]
                  (let [[header & rows :as lines] (str/split-lines block)]
                    (if (re-matches #"\d+:" header)
                      (do
                        (when (or (not= (parse-long (subs header 0 (dec (count header)))) (count shapes))
                                  (empty? rows) (not (apply = (map count rows)))
                                  (some #(not (re-matches #"[.#]+" %)) rows))
                          (throw (ex-info "invalid shape" {})))
                        (let [cells (vec (for [[y row] (map-indexed vector rows)
                                               [x c] (map-indexed vector row) :when (= c \#)] [x y]))]
                          (when (empty? cells) (throw (ex-info "empty shape" {})))
                          (let [left (apply min (map first cells)) top (apply min (map second cells))]
                            [(conj shapes (mapv (fn [[x y]] [(- x left) (- y top)]) cells)) regions])))
                      [shapes (into regions lines)])))
                [[] []] (str/split (str/trim (str/replace source "\r" "")) #"\n\s*\n"))]
    (when (empty? shapes) (throw (ex-info "missing shapes" {})))
    (count (filter (fn [line]
                     (let [[_ w h ns] (re-matches #"(\d+)x(\d+):\s*(\d+(?:\s+\d+)*)" (str/trim line))]
                       (when-not w (throw (ex-info "invalid region" {})))
                       (fits shapes (parse-long w) (parse-long h) (mapv parse-long (str/split ns #"\s+")))))
                   regions))))

(def cup [[0 0] [1 0] [2 0] [0 1] [0 2] [1 2] [2 2]])
(assert (fits [cup] 4 4 [2]))
(assert (not (fits [cup] 3 5 [2])))
(assert (fits [[[0 0] [1 0] [2 0]]] 1 3 [1]))
(assert (= 8 (count (orientations [[0 0] [0 1] [0 2] [1 2]]))))
(assert (= 1 (solve "0:\n##\n\n2x2: 2\n1x3: 2\n")))
(println "Clojure:" (solve (slurp "../input.txt")))
