(require '[clojure.string :as str])

(defn parse [text]
  (let [rows (str/split-lines (str/trim text))]
    (when (or (not= 5 (count rows)) (some #(or (not= 5 (count %)) (some (complement #{\. \#}) %)) rows))
      (throw (ex-info "Expected a 5 by 5 bug grid" {})))
    (reduce + (for [y (range 5) x (range 5) :when (= \# (get-in rows [y x]))] (bit-shift-left 1 (+ (* y 5) x))))))

(defn neighbours [i recursive]
  (let [x (mod i 5) y (quot i 5)]
    (mapcat (fn [[dx dy]]
              (let [nx (+ x dx) ny (+ y dy)]
                (cond
                  (and recursive (= [nx ny] [2 2])) (for [k (range 5)] [1 (cond (= dx 1) (* k 5) (= dx -1) (+ (* k 5) 4) (= dy 1) k :else (+ 20 k))])
                  (and recursive (or (< nx 0) (> nx 4) (< ny 0) (> ny 4))) [[-1 (cond (< nx 0) 11 (> nx 4) 13 (< ny 0) 7 :else 17)]]
                  (and (<= 0 nx 4) (<= 0 ny 4)) [[0 (+ (* ny 5) nx)]]
                  :else []))) [[1 0] [-1 0] [0 1] [0 -1]])))

(defn step [levels recursive]
  (let [ks (if (empty? levels) [0] (keys levels)) extra (if recursive 1 0)]
    (into {} (for [l (range (- (apply min ks) extra) (+ (apply max ks) extra 1))
                   :let [old (get levels l 0)
                         mask (reduce bit-or 0 (for [i (range 25) :when (not (and recursive (= i 12)))
                                                     :let [n (reduce + (for [[d j] (neighbours i recursive)] (bit-and 1 (bit-shift-right (get levels (+ l d) 0) j))))]
                                                     :when (or (= n 1) (and (= n 2) (not (bit-test old i))))] (bit-shift-left 1 i)))]
                   :when (not= mask 0)] [l mask]))))

(defn solve [text recursive minutes]
  (let [mask (parse text)]
    (if recursive
      (reduce + (map #(Long/bitCount %) (vals (nth (iterate #(step % true) {0 (bit-clear mask 12)}) minutes))))
      (loop [mask mask seen #{}]
        (if (seen mask) mask (recur (get (step {0 mask} false) 0 0) (conj seen mask)))))))

(defn checks []
  (let [sample "....#\n#..#.\n#..##\n..#..\n#...."]
    (assert (= 2129920 (solve sample false 200)))
    (assert (= 99 (solve sample true 10)))
    (assert (= 0 (solve ".....\n.....\n..#..\n.....\n....." true 0)))))

(defn answer [text part2] (solve text part2 200))
