(require '[clojure.string :as str])
(defn parse [source]
  (let [nodes (mapv (fn [line]
                      (let [[_ x y size used avail percent] (or (re-matches #"/dev/grid/node-x([0-9]+)-y([0-9]+)\s+([0-9]+)T\s+([0-9]+)T\s+([0-9]+)T\s+([0-9]+)%" line) (throw (ex-info "Invalid node" {})))
                            [x y size used avail percent] (mapv #(or (parse-long %) (throw (ex-info "Invalid integer" {}))) [x y size used avail percent])]
                        (when-not (and (pos? size) (<= 0 used size) (= avail (- size used)) (<= percent 100)) (throw (ex-info "Invalid capacity" {})))
                        {:x x :y y :size size :used used}))
                    (remove #(or (str/blank? %) (str/starts-with? % "root@") (str/starts-with? % "Filesystem")) (map str/trim (str/split-lines source))))]
    (when-not (= (count nodes) (count (set (map (juxt :x :y) nodes)))) (throw (ex-info "Duplicate node" {}))) nodes))
(defn bfs [initial goal? successors]
  (loop [q (conj clojure.lang.PersistentQueue/EMPTY [initial 0]) seen #{initial}]
    (when (empty? q) (throw (ex-info "Goal data cannot reach origin" {})))
    (let [[s d] (peek q)]
      (if (goal? s) d
          (let [[q seen] (reduce (fn [[q seen] next] (if (seen next) [q seen] [(conj q [next (inc d)]) (conj seen next)])) [(pop q) seen] (successors s))]
            (recur q seen))))))
(defn solve [source transfer]
  (let [nodes (parse source) n (count nodes) ids (range n)
        target (or (first (filter #(and (= 0 (:x (nodes %))) (= 0 (:y (nodes %)))) ids)) (throw (ex-info "Missing origin" {})))
        initial (mapv :used nodes)]
    (if-not transfer
      (count (for [a ids b ids :when (and (not= a b) (pos? (initial a)) (<= (initial a) (- (:size (nodes b)) (initial b))))] [a b]))
      (let [goal (apply max-key #(:x (nodes %)) (filter #(= 0 (:y (nodes %))) ids))
            _ (when (zero? (initial goal)) (throw (ex-info "Empty goal node" {})))
            adj (mapv (fn [a]
                        (vec (filter (fn [b]
                                       (= 1 (+ (abs (- (:x (nodes a)) (:x (nodes b))))
                                               (abs (- (:y (nodes a)) (:y (nodes b)))))))
                                     ids)))
                      ids)
            floor (apply min (map :size nodes)) open (set (filter #(<= (initial %) floor) ids))
            empty (filter #(zero? (initial %)) ids) positive (sort (filter pos? (map initial open)))
            max-size (reduce max 0 (map #(:size (nodes %)) open))
            walls (remove open ids)
            fast (and (= 1 (count empty)) (open goal) (open target) (seq positive)
                      (or (< (count positive) 2) (> (first positive) (- max-size (second positive))))
                      (every? (fn [w] (and (> (initial w) max-size) (< (- (:size (nodes w)) (initial w)) (first positive))
                                           (every? #(> (initial w) (- (:size (nodes %)) (initial %))) (remove open (adj w))))) walls))]
        (if fast
          (bfs [(first empty) goal] #(= (second %) target)
               (fn [[hole g]] (for [a (adj hole) :when (open a)] [a (if (= a g) hole g)])))
          (bfs [initial goal] #(= (second %) target)
               (fn [[used g]] (for [a ids :when (pos? (used a)) b (adj a) :when (<= (used a) (- (:size (nodes b)) (used b)))]
                                [(assoc used a 0 b (+ (used b) (used a))) (if (= a g) b g)]))))))))
(def sample "/dev/grid/node-x0-y0 10T 0T 10T 0%\n/dev/grid/node-x1-y0 10T 6T 4T 60%")
(assert (= 1 (solve sample false) (solve sample true)))
(assert (= 1 (solve "/dev/grid/node-x0-y0 10T 3T 7T 30%\n/dev/grid/node-x1-y0 10T 6T 4T 60%" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
