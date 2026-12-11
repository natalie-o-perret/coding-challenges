(ns coordinates (:require [clojure.string :as str]))
(defn solve [source part threshold]
  (let [ps (mapv (fn [line]
                   (let [[_ x y] (re-matches #"\s*(-?[0-9]+),\s*(-?[0-9]+)\s*" line)]
                     (assert x "Invalid coordinate")
                     (let [p [(parse-long x) (parse-long y)]]
                       (assert (every? #(and (some? %) (<= -1000000000 % 1000000000)) p)) p)))
                 (remove str/blank? (str/split-lines source)))
        _ (assert (and (seq ps) (= (count ps) (count (distinct ps)))))
        xs (sort (map first ps)) ys (sort (map second ps))
        xmin (first xs) xmax (last xs) ymin (first ys) ymax (last ys)]
    (if (= part 1)
      (let [[areas infinite]
            (reduce (fn [[areas infinite] [x y]]
                      (let [ds (mapv (fn [[px py]] (+ (abs (- x px)) (abs (- y py)))) ps)
                            best (apply min ds) owners (keep-indexed #(when (= %2 best) %1) ds)]
                        (if (= 1 (count owners))
                          (let [i (first owners)] [(update areas i inc) (if (or (= x xmin) (= x xmax) (= y ymin) (= y ymax)) (conj infinite i) infinite)])
                          [areas infinite])))
                    [(vec (repeat (count ps) 0)) #{}]
                    (for [y (range ymin (inc ymax)) x (range xmin (inc xmax))] [x y]))]
        (apply max 0 (keep-indexed #(when-not (infinite %1) %2) areas)))
      (let [minimum (+ (reduce + (map #(abs (- % (nth xs (quot (count ps) 2)))) xs))
                       (reduce + (map #(abs (- % (nth ys (quot (count ps) 2)))) ys)))]
        (if (<= threshold minimum) 0
            (let [margin (quot (dec threshold) (count ps))
                  yc (vec (sort (for [y (range (- ymin margin) (inc (+ ymax margin)))] (reduce + (map #(abs (- y %)) ys)))))]
              (reduce + (for [x (range (- xmin margin) (inc (+ xmax margin)))]
                          (let [limit (- threshold (reduce + (map #(abs (- x %)) xs)))]
                            (loop [lo 0 hi (count yc)]
                              (if (= lo hi) lo (let [mid (quot (+ lo hi) 2)] (if (< (yc mid) limit) (recur (inc mid) hi) (recur lo mid))))))))))))))
