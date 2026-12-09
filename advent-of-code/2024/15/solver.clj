(require '[clojure.string :as str] '[clojure.set :as set])
(defn solve [source wide]
  (let [[grid moves :as parts] (str/split (str/trim (str/replace source "\r\n" "\n")) #"\n\n" 2)
        rows (str/split-lines grid) scale (if wide 2 1)]
    (assert (and (= 2 (count parts)) (seq (first rows)) (every? #(and (= (count %) (count (first rows))) (re-matches #"[#.@O]+" %)) rows)))
    (let [cells (for [y (range (count rows)) x (range (count (first rows)))] [[(* scale x) y] (nth (nth rows y) x)])
          _ (doseq [y (range (count rows)) x (range (count (first rows))) :when (or (zero? x) (zero? y) (= x (dec (count (first rows)))) (= y (dec (count rows))))] (assert (= \# (nth (nth rows y) x))))
          walls (set (for [[[x y] c] cells :when (= c \#) i (range scale)] [(+ x i) y]))
          boxes (set (for [[p c] cells :when (= c \O)] p))
          players (for [[p c] cells :when (= c \@)] p)]
      (assert (= 1 (count players)))
      (let [[boxes _] (reduce (fn [[boxes [px py :as player]] c]
                                (let [[dx dy :as dir] ({\< [-1 0] \> [1 0] \^ [0 -1] \v [0 1]} c)
                                      _ (assert dir) target [(+ px dx) (+ py dy)]
                                      moving (loop [todo [target] moving #{}]
                                               (if (empty? todo) moving
                                                   (let [[x y :as p] (peek todo) b (cond (boxes p) p (and wide (boxes [(dec x) y])) [(dec x) y])]
                                                     (cond
                                                       (walls p) nil
                                                       (or (nil? b) (moving b)) (recur (pop todo) moving)
                                                       :else (let [[bx by] b dest (for [i (range scale) :let [nx (+ bx i dx) ny (+ by dy)] :when (not (and (= ny by) (<= bx nx) (< nx (+ bx scale))))] [nx ny])]
                                                               (recur (into (pop todo) dest) (conj moving b)))))))]
                                  (if (nil? moving) [boxes player]
                                      [(into (set/difference boxes moving) (map (fn [[x y]] [(+ x dx) (+ y dy)]) moving)) target])))
                              [boxes (first players)] (remove #(Character/isWhitespace ^char %) moves))]
        (reduce + 0 (map (fn [[x y]] (+ (* 100 y) x)) boxes))))))
(assert (= 103 (solve "#####\n#@O.#\n#####\n\n>" false)))
(assert (= 105 (solve "#####\n#@O.#\n#####\n\n>>" true)))
(assert (= 204 (solve "#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^" true)))
