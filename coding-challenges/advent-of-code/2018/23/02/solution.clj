(require '[clojure.string :as str])
(defn distance [p c size]
  (reduce + (map (fn [x lo] (max 0 (- lo x) (- x (+ lo size -1)))) p c)))
(defn solve [source]
  (let [bots (mapv (fn [line]
                     (let [m (re-matches #"pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)" (str/trim line))]
                       (assert m "Invalid bot") (mapv bigint (rest m))))
                   (remove str/blank? (str/split-lines source)))
        _ (assert (seq bots) "No bots")
        low (mapv (fn [k] (apply min (map #(- (% k) (% 3)) bots))) (range 3))
        span (apply max (map (fn [k] (- (apply max (map #(+ (% k) (% 3)) bots)) (low k))) (range 3)))
        size (first (drop-while #(<= % span) (iterate #(* 2 %) 1N)))
        queue (java.util.PriorityQueue. 11 (reify java.util.Comparator (compare [_ a b] (clojure.core/compare a b))))
        add (fn [c s] (.add queue [(- (count (filter #(<= (distance (take 3 %) c s) (% 3)) bots))) (distance [0 0 0] c s) s c]))]
    (add low size)
    (loop []
      (let [[_ d s c] (.remove queue)]
        (if (= s 1) d
            (let [half (quot s 2)]
              (doseq [x [0 half] y [0 half] z [0 half]] (add (mapv + c [x y z]) half))
              (recur)))))))
(assert (= 10 (solve "pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0")))
(assert (= 2 (solve "pos=<5,0,0>, r=0\npos=<2,0,0>, r=0")))
(assert (= 14 (solve "pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
