(require '[clojure.string :as s])
(defn step-secret [n]
  (let [n (bit-and 16777215 (bit-xor n (bit-shift-left n 6)))
        n (bit-and 16777215 (bit-xor n (bit-shift-right n 5)))]
    (bit-and 16777215 (bit-xor n (bit-shift-left n 11)))))
(defn solve [text part]
  (let [[total totals]
        (reduce (fn [[total totals] token]
                  (let [seed (parse-long token)]
                    (assert (and seed (<= 0 seed)))
                    (loop [i 0 n seed prev (mod seed 10) key 0 seen #{} totals totals]
                      (if (= i 2000) [(+' total n) totals]
                          (let [n (step-secret n) price (mod n 10)
                                key (+ (* (mod key 6859) 19) (- price prev) 9)
                                fresh (and (>= i 3) (not (seen key)))]
                            (recur (inc i) n price key (if fresh (conj seen key) seen)
                                   (if fresh (update totals key (fnil +' 0) price) totals)))))))
                [0 {}] (s/split (s/trim text) #"\s+"))]
    (if (= part 1) total (reduce max 0 (vals totals)))))
