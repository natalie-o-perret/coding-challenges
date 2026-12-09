(require '[clojure.string :as str])

(defn display [source w h]
  (reduce (fn [p line]
            (if-let [[_ a b] (re-matches #"rect ([0-9]+)x([0-9]+)" line)]
              (let [a (parse-long a) b (parse-long b)] (assert (and (<= a w) (<= b h))) (reduce #(assoc-in %1 %2 true) p (for [y (range b) x (range a)] [y x])))
              (let [[_ axis a b] (re-matches #"rotate (row y|column x)=([0-9]+) by ([0-9]+)" line)
                    _ (assert axis "invalid instruction") a (parse-long a) b (parse-long b)]
                (if (= axis "row y")
                  (do (assert (< a h)) (reduce (fn [q x] (assoc-in q [a (mod (+ x b) w)] (get-in p [a x]))) p (range w)))
                  (do (assert (< a w)) (reduce (fn [q y] (assoc-in q [(mod (+ y b) h) a] (get-in p [y a]))) p (range h)))))))
          (vec (repeat h (vec (repeat w false)))) (str/split-lines (str/trim source))))

(defn solve [source part]

  (let [p (display source 50 6)]
    (if (= part 1) (str (count (filter true? (mapcat identity p))))
        (str/join "\n" (map #(apply str (map (fn [b] (if b \# \.)) %)) p)))))

(assert (= (solve "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1" 1) (nth ["6" "....#.#...........................................\n#.#...............................................\n.#................................................\n.#................................................\n..................................................\n.................................................."] (dec 1))))
(assert (= (display "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1" 7 3) (mapv (fn [row] (mapv #(= % \#) row)) [".#..#.#" "#.#...." ".#....."])))
(println (str "Clojure: " (solve (slurp "../input.txt") 1)))
