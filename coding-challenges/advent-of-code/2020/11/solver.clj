(ns solver (:require [clojure.string :as str]))
(defn solve [source part]
  (let [rows (str/split-lines (str/trim source)) h (count rows) w (count (first rows))]
    (assert (and (pos? w) (every? #(and (= w (count %)) (every? #{\. \L \#} %)) rows)))
    (let [seats (set (for [y (range h) x (range w) :when (not= \. (get-in rows [y x]))] [y x]))
          initial (set (filter #(= \# (get-in rows %)) seats))
          neighbours (into {} (for [[y x :as p] seats]
                                [p (vec (keep (fn [[dy dx]]
                                                (loop [ny (+ y dy) nx (+ x dx)]
                                                  (when (and (<= 0 ny) (< ny h) (<= 0 nx) (< nx w))
                                                    (cond (seats [ny nx]) [ny nx]
                                                          (= part 1) nil
                                                          :else (recur (+ ny dy) (+ nx dx))))))
                                              (for [dy [-1 0 1] dx [-1 0 1] :when (not= [dy dx] [0 0])] [dy dx])))]))]
      (loop [occupied initial]
        (let [next (set (filter (fn [p] (let [n (count (filter occupied (neighbours p)))] (if (occupied p) (< n (if (= part 1) 4 5)) (zero? n)))) seats))]
          (if (= next occupied) (count next) (recur next)))))))
(let [s "L.LL.LL.LL\nLLLLLLL.LL\nL.L.L..L..\nLLLL.LL.LL\nL.LL.LL.LL\nL.LLLLL.LL\n..L.L.....\nLLLLLLLLLL\nL.LLLLLL.L\nL.LLLLL.LL"] (assert (= 37 (solve s 1))) (assert (= 26 (solve s 2))))
(assert (= 0 (solve "..." 2)))
