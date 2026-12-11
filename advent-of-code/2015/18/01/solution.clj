(require '[clojure.string :as str])

(defn solve [source steps stuck?]
  (let [rows (mapv #(str/replace % #"\r$" "") (str/split (str/replace source #"[\r\n]+$" "") #"\n" -1))
        height (count rows)
        width (count (first rows))]
    (when (or (neg? steps) (zero? width)
              (some #(or (not= width (count %)) (some (complement #{\# \.}) %)) rows))
      (throw (ex-info "Invalid grid or step count" {})))
    (let [cells (for [y (range height) x (range width)] [x y])
          corners (if stuck? (set [[0 0] [(dec width) 0] [0 (dec height)] [(dec width) (dec height)]]) #{})
          initial (into corners (filter (fn [[x y]] (= \# (get-in rows [y x]))) cells))
          advance (fn [lights]
                    (into corners
                          (filter (fn [[x y :as cell]]
                                    (let [neighbours (count (for [dy [-1 0 1] dx [-1 0 1]
                                                                  :when (and (not= [0 0] [dx dy])
                                                                             (contains? lights [(+ x dx) (+ y dy)]))]
                                                              1))]
                                      (or (= 3 neighbours) (and (= 2 neighbours) (contains? lights cell)))))
                                  cells)))]
      (count (nth (iterate advance initial) steps)))))

(def sample ".#.#.#\n...##.\n#....#\n..#...\n#.#..#\n####..")
(assert (= 4 (solve sample 4 false)))
(assert (= 17 (solve sample 5 true)))
(assert (= 0 (solve "...\n...\n..." 100 false)))
(assert (= 4 (solve "...\n...\n..." 100 true)))
(assert (= 4 (solve "...\n...\n..." 0 true)))
(assert (= 2 (solve "###\n..." 1 false)))
(assert (= 1 (solve "###" 1 false)))
(assert (= 1 (solve "." 100 true)))
(assert (= 2 (solve "..." 100 true)))
(assert (= 2 (solve ".\n.\n." 100 true)))
(assert (= 0 (solve "#" 1 false)))
(doseq [invalid ["" "..\n." ".x" " ."]]
  (assert (try (solve invalid 1 false) false (catch Exception _ true))))

(println (str "Clojure: " (solve (slurp "../input.txt") 100 false)))
