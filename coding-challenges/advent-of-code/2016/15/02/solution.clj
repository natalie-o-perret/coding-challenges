(require '[clojure.string :as str])
(defn gcd [a b] (if (zero? b) a (recur b (mod a b))))
(defn solve [text extra]
  (let [discs (mapv (fn [index line]
                      (let [m (re-matches #"Disc #(\d+) has (\d+) positions; at time=0, it is at position (\d+)\." (str/trim line))]
                        (assert m)
                        (let [[i size pos] (map parse-long (rest m))]
                          (assert (and (= i (inc index)) (pos? size) (<= 0 pos) (< pos size)))
                          [size pos]))) (range) (str/split-lines (str/trim text)))
        discs (if extra (conj discs [11 0]) discs)]
    (first (reduce (fn [[time step] [i [size pos]]]
                     (let [d (gcd step size)]
                       (assert (zero? (mod (+ time i pos) d)))
                       [(loop [t time] (if (zero? (mod (+ t i pos) size)) t (recur (+ t step))))
                        (* (quot step d) size)])) [0 1] (map-indexed (fn [i disc] [(inc i) disc]) discs)))))
(def sample "Disc #1 has 5 positions; at time=0, it is at position 4.\nDisc #2 has 2 positions; at time=0, it is at position 1.")
(assert (= 5 (solve sample false)))
(assert (= 85 (solve sample true)))
(println "Clojure:" (solve (slurp "../input.txt") (= "02" (.getName (java.io.File. (System/getProperty "user.dir"))))))
