(require '[clojure.string :as str])
(defn solve [source minutes]
  (when (neg? minutes) (throw (ex-info "Negative minute count" {})))
  (let [rows (str/split-lines (str/trim source)) w (count (first rows)) h (count rows)]
    (when (or (zero? w) (some #(or (not= w (count %)) (some (complement #{\. \| \#}) %)) rows)) (throw (ex-info "Invalid grid" {})))
    (loop [state (vec (apply str rows)) t 0 seen {}]
      (if (= t minutes) (* (count (filter #{\|} state)) (count (filter #{\#} state)))
          (let [old (get seen state) skip (if old (quot (- minutes t) (- t old)) 0)]
            (if (pos? skip) (recur state (+ t (* skip (- t old))) seen)
                (recur (vec (for [y (range h) x (range w)]
                              (let [n (frequencies (for [ny (range (max 0 (dec y)) (min h (+ y 2))) nx (range (max 0 (dec x)) (min w (+ x 2))) :when (not= [x y] [nx ny])] (state (+ nx (* ny w))))) c (state (+ x (* y w))) trees (get n \| 0) yards (get n \# 0)]
                                (cond (and (= c \.) (>= trees 3)) \| (and (= c \|) (>= yards 3)) \# (and (= c \#) (or (zero? trees) (zero? yards))) \. :else c)))) (inc t) (assoc seen state t))))))))
(defn check []
  (let [cycle "#....|..|.|.\n..|.#.#||...\n..#|.|..|#|#\n#..##|||.#|.\n...|#|||#...\n|||#||##|#..\n#....|.||###\n|||||||##.#|\n.#|.|.#.|###\n.|.|.#.|#...\n....|.||..||\n.|##.#||.|||"]
    (assert (= 160 (solve cycle 10)))
    (assert (= 360 (solve cycle 1000000000))))
  (assert (= 1147 (solve ".#.#...|#.\n.....#|##|\n.|..|...#.\n..|#.....#\n#.#|||#|#|\n...#.||...\n.|....|...\n||...#|.#|\n|.||||..|.\n...#.|..|." 10)))
  (assert (= 0 (solve ".|\n#." 1000000000))))
