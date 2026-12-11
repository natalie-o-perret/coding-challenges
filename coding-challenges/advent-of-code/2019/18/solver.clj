(require '[clojure.string :as str])

(defn answer [text part2]
  (let [rows (str/split-lines (str/trim text)) w (count (first rows)) h (count rows)
        _ (when (or (zero? w) (some #(or (not= w (count %)) (some (complement (set "#.@abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ")) %)) rows)) (throw (ex-info "Invalid key maze" {})))
        grid (vec (apply str rows)) starts (vec (keep-indexed #(when (= %2 \@) %1) grid))
        [grid starts] (if (and part2 (= 1 (count starts)))
                        (let [p (first starts) x (mod p w) y (quot p w)]
                          (when (or (not (< 0 x (dec w))) (not (< 0 y (dec h))) (some #(not (#{\. \@} (grid (+ p %)))) (for [dy [-1 0 1] dx [-1 0 1]] (+ (* dy w) dx)))) (throw (ex-info "Cannot split entrance" {})))
                          [(reduce #(assoc %1 (+ p %2) \#) grid [0 1 -1 w (- w)]) (vec (for [dy [-1 1] dx [-1 1]] (+ p (* dy w) dx)))]) [grid starts])
        _ (when (not= (count starts) (if part2 4 1)) (throw (ex-info "Wrong number of entrances" {})))
        keys (filter #(<= (int \a) (int %) (int \z)) grid)
        _ (when (not= (count keys) (count (set keys))) (throw (ex-info "Duplicate key" {})))
        goal (reduce + (map #(bit-shift-left 1 (- (int %) (int \a))) keys))
        reachable (memoize (fn [start held]
                             (loop [q (conj clojure.lang.PersistentQueue/EMPTY [start 0]) seen #{start} found []]
                               (if (empty? q) found
                                   (let [[p d] (peek q) x (mod p w) y (quot p w)
                                         [q seen found] (reduce (fn [[q seen found] [nx ny]]
                                                                  (if (or (< nx 0) (>= nx w) (< ny 0) (>= ny h)) [q seen found]
                                                                      (let [p (+ (* ny w) nx) c (grid p) code (int c) key (if (<= 97 code 122) (bit-shift-left 1 (- code 97)) 0)]
                                                                        (if (or (= c \#) (seen p) (and (<= 65 code 90) (zero? (bit-and held (bit-shift-left 1 (- code 65)))))) [q seen found]
                                                                            (if (and (pos? key) (zero? (bit-and held key))) [q (conj seen p) (conj found [p key (inc d)])] [(conj q [p (inc d)]) (conj seen p) found])))))
                                                                [(pop q) seen found] [[(dec x) y] [(inc x) y] [x (dec y)] [x (inc y)]])]
                                     (recur q seen found))))))
        queue (java.util.PriorityQueue. 11 (reify java.util.Comparator (compare [_ a b] (compare (first a) (first b)))))
        best (java.util.HashMap.) start [starts 0]]
    (.put best start 0) (.add queue [0 start])
    (loop []
      (when (.isEmpty queue) (throw (ex-info "Unreachable keys" {})))
      (let [[d [positions held :as state]] (.poll queue)]
        (cond
          (not= d (.get best state)) (recur)
          (= held goal) d
          :else (do (doseq [robot (range (count starts)) [p key steps] (reachable (positions robot) held)
                            :let [next [(assoc positions robot p) (bit-or held key)] cost (+ d steps)]
                            :when (< cost (get best next Long/MAX_VALUE))]
                      (.put best next cost) (.add queue [cost next]))
                    (recur)))))))

(defn checks []
  (assert (= 8 (answer "#########\n#b.A.@.a#\n#########" false)))
  (assert (= 4 (answer "#######\n#@.a.b#\n#######" false)))
  (assert (= 8 (answer "#######\n#a.#Cd#\n##...##\n##.@.##\n##...##\n#cB#Ab#\n#######" true)))
  (assert (= 24 (answer "###############\n#d.ABC.#.....a#\n######@#@######\n###############\n######@#@######\n#b.....#.....c#\n###############" true))))
