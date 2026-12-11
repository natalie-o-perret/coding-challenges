(require '[clojure.string :as str])
(defn solve [source whole]
  (let [text (str/trim source)]
    (assert (re-matches #"[0-9]+" text))
    (let [sizes (mapv #(- (int %) 48) text)
          disk (long-array (mapcat (fn [i n] (repeat n (if (even? i) (quot i 2) -1))) (range) sizes))]
      (if whole
        (doseq [id (range (quot (dec (count sizes)) 2) -1 -1)
                :let [size (sizes (* 2 id))] :when (pos? size)]
          (let [start (first (filter #(= id (aget disk %)) (range (alength disk))))]
            (loop [p 0]
              (when (< p start)
                (if (not= -1 (aget disk p)) (recur (inc p))
                    (let [end (loop [q p] (if (and (< q start) (= -1 (aget disk q))) (recur (inc q)) q))]
                      (if (>= (- end p) size)
                        (dotimes [j size] (aset-long disk (+ p j) id) (aset-long disk (+ start j) -1))
                        (recur end))))))))
        (loop [l 0 r (dec (alength disk))]
          (when (< l r)
            (cond
              (>= (aget disk l) 0) (recur (inc l) r)
              (< (aget disk r) 0) (recur l (dec r))
              :else (do (aset-long disk l (aget disk r)) (aset-long disk r -1) (recur l r))))))
      (reduce +' 0 (map-indexed (fn [i id] (if (neg? id) 0 (*' i id))) disk)))))
(assert (= 1928 (solve "2333133121414131402" false)))
(assert (= 2858 (solve "2333133121414131402" true)))
(assert (= 12 (solve "12023" true)))
(assert (= 0 (solve "0" false)))
