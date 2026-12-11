(require '[clojure.string :as str])

(defn solve [source part]

  (let [board (if (= part 1) ["123" "456" "789"] ["  1  " " 234 " "56789" " ABC " "  D  "])
        start (if (= part 1) [1 1] [0 2])
        move (fn [[x y] c] (let [[dx dy] (or ({\U [0 -1] \D [0 1] \L [-1 0] \R [1 0]} c) (throw (ex-info "invalid direction" {})))
                                 a (+ x dx) b (+ y dy)]
                             (if (and (<= 0 b) (< b (count board)) (<= 0 a) (< a (count (board b))) (not= \space (nth (board b) a))) [a b] [x y])))
        positions (rest (reductions (fn [p line] (reduce move p line)) start (str/split-lines (str/trim source))))]
    (apply str (map (fn [[x y]] (nth (board y) x)) positions))))

(assert (= (solve "ULL\nRRDDD\nLURDL\nUUUUD" 1) (nth ["1985" "5DB3"] (dec 1))))
(println (str "Clojure: " (solve (slurp "../input.txt") 1)))
