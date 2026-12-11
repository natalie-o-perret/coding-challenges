(require '[clojure.string :as str])
(defn distances [cells seeds reverse]
  (let [queue (java.util.PriorityQueue. 11 (reify java.util.Comparator (compare [_ a b] (compare (first a) (first b)))))
        dist (atom (zipmap seeds (repeat 0)))]
    (doseq [s seeds] (.add queue [0 s]))
    (while (not (.isEmpty queue))
      (let [[score [x y d :as state]] (.poll queue)]
        (when (= score (@dist state))
          (let [[dx dy] (nth [[1 0] [0 1] [-1 0] [0 -1]] d) sign (if reverse -1 1)]
            (doseq [[next cost] [[[x y (mod (inc d) 4)] 1000] [[x y (mod (+ d 3) 4)] 1000] [[(+ x (* sign dx)) (+ y (* sign dy)) d] 1]]
                    :when (and (cells (subvec next 0 2)) (< (+ score cost) (get @dist next Long/MAX_VALUE)))]
              (swap! dist assoc next (+ score cost)) (.add queue [(+ score cost) next]))))))
    @dist))
(defn solve [source tiles]
  (let [rows (str/split-lines source)]
    (assert (and (seq rows) (seq (first rows)) (every? #(and (= (count %) (count (first rows))) (re-matches #"[#.SE]+" %)) rows)))
    (let [grid (into {} (for [y (range (count rows)) x (range (count (first rows)))] [[x y] (nth (nth rows y) x)]))
          starts (for [[p c] grid :when (= c \S)] p) ends (for [[p c] grid :when (= c \E)] p)
          _ (assert (and (= 1 (count starts)) (= 1 (count ends))))
          cells (set (for [[p c] grid :when (not= c \#)] p))
          forward (distances cells [(conj (first starts) 0)] false)
          reachable (keep #(forward (conj (first ends) %)) (range 4))
          _ (assert (seq reachable)) best (apply min reachable)]
      (if-not tiles best
              (let [backward (distances cells (mapv #(conj (first ends) %) (range 4)) true)]
                (count (set (for [[s n] forward :when (= best (+ n (get backward s Long/MAX_VALUE)))] (subvec s 0 2)))))))))
(assert (= 2 (solve "#####\n#S.E#\n#####" false)))
(assert (= 2002 (solve "#####\n#E.S#\n#####" false)))
(assert (= 12 (solve "#######\n#.....#\n#S#.#E#\n#.....#\n#######" true)))
