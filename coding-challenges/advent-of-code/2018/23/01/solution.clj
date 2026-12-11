(require '[clojure.string :as str])
(defn solve [source]
  (let [bots (mapv (fn [line]
                     (let [m (re-matches #"pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)" (str/trim line))]
                       (assert m "Invalid bot") (mapv bigint (rest m))))
                   (remove str/blank? (str/split-lines source)))
        best (reduce (fn [a b] (if (> (b 3) (a 3)) b a)) bots)]
    (count (filter #(<= (reduce + (map (fn [a b] (abs (- a b))) (take 3 %) (take 3 best))) (best 3)) bots))))
(assert (= 2 (solve "pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0")))
(assert (= 2 (solve "pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0")))
(assert (= 1 (solve "pos=<5,0,0>, r=0\npos=<2,0,0>, r=0")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
