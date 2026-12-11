(require '[clojure.string :as str])
(defn solve [favourite target reachable]
  (assert (<= 0 favourite))
  (loop [queue (conj clojure.lang.PersistentQueue/EMPTY [1 1 0]) seen #{[1 1]}]
    (if (empty? queue) (if reachable (count seen) (throw (ex-info "Unreachable target" {})))
        (let [[x y d] (peek queue)]
          (cond
            (and (not reachable) (= [x y] target)) d
            (and reachable (= d 50)) (recur (pop queue) seen)
            :else (let [next (filter (fn [[a b]] (and (<= 0 a) (<= 0 b) (not (seen [a b])) (even? (Long/bitCount (+ (* a a) (* 3 a) (* 2 a b) b (* b b) favourite))))) [[(dec x) y] [(inc x) y] [x (dec y)] [x (inc y)]])]
                    (recur (reduce (fn [q [a b]] (conj q [a b (inc d)])) (pop queue) next) (into seen next))))))))
(assert (= 11 (solve 10 [7 4] false)))
(assert (= 151 (solve 10 [7 4] true)))
(println "Clojure:" (solve (parse-long (str/trim (slurp "../input.txt"))) [31 39] (= "02" (.getName (java.io.File. (System/getProperty "user.dir"))))))
