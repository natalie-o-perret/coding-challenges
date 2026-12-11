(require '[clojure.string :as str])
(defn words [s] (re-seq #"\S+" s))
(defn solve [source part]
  (let [n (parse-long (str/trim source))]
    (assert (pos? n))
    (if (= part 1)
      (let [r (first (drop-while #(< (* (inc (* 2 %)) (inc (* 2 %))) n) (range)))]
        (str (if (zero? r) 0 (+ r (abs (- (mod (- (* (inc (* 2 r)) (inc (* 2 r))) n) (* 2 r)) r))))))
      (loop [cells {[0 0] 1} x 0 y 0 length 1 direction 0 remaining 1]
        (let [[dx dy] (nth [[1 0] [0 1] [-1 0] [0 -1]] direction) x (+ x dx) y (+ y dy)
              value (reduce + (for [ox [-1 0 1] oy [-1 0 1]] (get cells [(+ x ox) (+ y oy)] 0)))
              end (= remaining 1) length (if (and end (odd? direction)) (inc length) length)]
          (if (> value n) (str value)
              (recur (assoc cells [x y] value) x y length (if end (mod (inc direction) 4) direction) (if end length (dec remaining)))))))))
(assert (= "2" (solve "1" 2)))
(assert (= "23" (solve "12" 2)))
(assert (= "25" (solve "23" 2)))
(println "Clojure:" (solve (slurp "../input.txt") 2))
