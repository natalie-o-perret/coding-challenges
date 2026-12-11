(require '[clojure.string :as str])

(defn shortest-route [text return-home?]
  (let [grid (vec (str/split-lines (str/replace text #"[\r\n]+$" "")))
        width (count (first grid))]
    (when (or (zero? width) (not-every? #(= width (count %)) grid))
      (throw (ex-info "Expected a rectangular maze" {})))
    (let [points (reduce (fn [points [x y cell]]
                           (cond
                             (<= (int \0) (int cell) (int \9))
                             (do (when (contains? points cell) (throw (ex-info "Duplicate numbered location" {})))
                                 (assoc points cell [x y]))
                             (#{\# \.} cell) points
                             :else (throw (ex-info "Invalid maze cell" {}))))
                         (sorted-map)
                         (for [y (range (count grid)), x (range width)] [x y (get-in grid [y x])]))]
      (when-not (contains? points \0) (throw (ex-info "Missing start" {})))
      (let [locations (vec (vals points)), n (count locations)
            distances (mapv (fn [start]
                              (let [visited
                                    (loop [queue (conj clojure.lang.PersistentQueue/EMPTY start), visited {start 0}]
                                      (if (empty? queue) visited
                                          (let [[x y :as p] (peek queue)
                                                next (filter (fn [[nx ny :as q]]
                                                               (and (<= 0 nx (dec width)) (<= 0 ny (dec (count grid)))
                                                                    (not= \# (get-in grid [ny nx])) (not (contains? visited q))))
                                                             [[(dec x) y] [(inc x) y] [x (dec y)] [x (inc y)]])]
                                            (recur (into (pop queue) next) (reduce #(assoc %1 %2 (inc (visited p))) visited next)))))]
                                (mapv #(or (visited %) (throw (ex-info "Unreachable numbered location" {}))) locations))) locations)
            full (bit-shift-left 1 n)
            dp (reduce (fn [dp mask]
                         (reduce (fn [dp [last target]]
                                   (if-let [cost (get dp [mask last])]
                                     (if (zero? (bit-and mask (bit-shift-left 1 target)))
                                       (let [key [(bit-or mask (bit-shift-left 1 target)) target]
                                             value (+' cost (get-in distances [last target]))]
                                         (update dp key #(if % (min % value) value))) dp) dp))
                                 dp (for [last (range n), target (range n)] [last target])))
                       {[1 0] 0} (range 1 full))]
        (apply min (keep (fn [last]
                           (when-let [cost (get dp [(dec full) last])]
                             (+' cost (if return-home? (get-in distances [last 0]) 0)))) (range n)))))))

(def sample "###########\n#0.1.....2#\n#.#######.#\n#4.......3#\n###########")
(assert (= 14 (shortest-route sample false)))
(assert (= 20 (shortest-route sample true)))
(assert (= 2 (shortest-route "0.2" false)))
(assert (= 0 (shortest-route "0" true)))
(println (str "Clojure: " (shortest-route (slurp "../input.txt") false)))
