(require '[clojure.string :as str])
(defn solve-mode [source risk-only]
  (let [[_ ds xs ys] (re-matches #"depth: (\d+)\s+target: (\d+),(\d+)" (str/trim source))]
    (when-not ds (throw (ex-info "Invalid cave" {})))
    (let [depth (parse-long ds) tx (parse-long xs) ty (parse-long ys) erosion (atom {})]
      (letfn [(erode [x y]
                (loop [pending [[x y]]]
                  (if (empty? pending) (get @erosion [x y])
                      (let [[a b :as p] (peek pending)
                            base (or (= p [0 0]) (= p [tx ty]) (zero? a) (zero? b))]
                        (cond
                          (contains? @erosion p) (recur (pop pending))
                          (and (not base) (not (contains? @erosion [(dec a) b]))) (recur (conj pending [(dec a) b]))
                          (and (not base) (not (contains? @erosion [a (dec b)]))) (recur (conj pending [a (dec b)]))
                          :else (let [geo (cond (or (= p [0 0]) (= p [tx ty])) 0 (zero? b) (* a 16807) (zero? a) (* b 48271) :else (* (get @erosion [(dec a) b]) (get @erosion [a (dec b)])))]
                                  (swap! erosion assoc p (mod (+' geo depth) 20183))
                                  (recur (pop pending))))))))
              (region [x y] (mod (erode x y) 3))]
        (let [risk (reduce + (for [y (range (inc ty)) x (range (inc tx))] (region x y)))
              queue (java.util.PriorityQueue. 11 (reify java.util.Comparator (compare [_ a b] (compare (first a) (first b)))))]
          (if risk-only [risk 0] (do
                                   (when (= 1 (region 0 0)) (throw (ex-info "Torch forbidden at endpoint" {})))
                                   (.add queue [0 [0 0 1]])
                                   (loop [distances {[0 0 1] 0}]
                                     (let [[time [x y tool :as p]] (.remove queue)]
                                       (cond (not= time (distances p)) (recur distances)
                                             (= p [tx ty 1]) [risk time]
                                             :else
                                             (let [neighbours (cons [[x y (- 3 (region x y) tool)] 7]
                                                                    (for [[nx ny] [[(dec x) y] [(inc x) y] [x (dec y)] [x (inc y)]] :when (and (>= nx 0) (>= ny 0) (not= tool (region nx ny)))] [[nx ny tool] 1]))]
                                               (recur (reduce (fn [ds [q cost]] (let [value (+ time cost)] (if (< value (get ds q Long/MAX_VALUE)) (do (.add queue [value q]) (assoc ds q value)) ds))) distances neighbours)))))))))))))
(defn solve [source] (solve-mode source false))
(defn risk [source] (first (solve-mode source true)))
(defn check []
  (assert (= 1 (risk "depth: 1\ntarget: 0,0")))
  (assert (= [11 9] (solve "depth: 27\ntarget: 2,5")))
  (assert (= [114 45] (solve "depth: 510\ntarget: 10,10")))
  (assert (= [0 0] (solve "depth: 0\ntarget: 0,0")))
  (assert (= [6 2] (solve "depth: 2\ntarget: 1,1"))))
