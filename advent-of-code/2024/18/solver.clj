(require '[clojure.string :as s])
(defn distance [points size prefix]
  (let [blocked (set (take prefix points)) end [(dec size) (dec size)]]
    (if (or (blocked [0 0]) (blocked end)) -1
        (loop [q (conj clojure.lang.PersistentQueue/EMPTY [[0 0] 0]) seen #{[0 0]}]
          (if (empty? q) -1
              (let [[[x y :as p] d] (peek q)]
                (if (= p end) d
                    (let [next (filter (fn [[u v :as p]] (and (<= 0 u (dec size)) (<= 0 v (dec size)) (not (blocked p)) (not (seen p))))
                                       [[(inc x) y] [(dec x) y] [x (inc y)] [x (dec y)]])]
                      (recur (into (pop q) (map #(vector % (inc d)) next)) (into seen next))))))))))
(defn solve [text part size prefix]
  (let [points (mapv (fn [line] (let [p (mapv parse-long (s/split line #","))]
                                  (assert (and (= 2 (count p)) (every? #(and % (<= 0 % (dec size))) p))) p)) (s/split-lines (s/trim text)))]
    (if (= part 1) (str (distance points size (min prefix (count points))))
        (do (assert (neg? (distance points size (count points))) "No blocking byte")
            (loop [lo 0 hi (count points)]
              (if (= 1 (- hi lo)) (s/join "," (nth points (dec hi)))
                  (let [mid (quot (+ lo hi) 2)]
                    (if (neg? (distance points size mid)) (recur lo mid) (recur mid hi)))))))))
