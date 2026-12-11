(require '[clojure.string :as str])
(defn solve [source tree w h]
  (let [robots (mapv (fn [line] (let [m (re-matches #"p=(-?\d+),(-?\d+) v=(-?\d+),(-?\d+)" line)] (assert m) (mapv parse-long (rest m)))) (str/split-lines source))
        positions (fn [t] (mapv (fn [[x y vx vy]] [(mod (+ (mod x w) (* t (mod vx w))) w) (mod (+ (mod y h) (* t (mod vy h))) h)]) robots))]
    (assert (seq robots))
    (if tree
      ;; Maximise picture adjacency over the complete period, penalising overlaps.
      (let [gcd (fn gcd [a b] (if (zero? b) a (gcd b (mod a b))))
            score (fn [t] (let [ps (set (positions t)) adjacent (count (for [[x y] ps q [[(inc x) y] [x (inc y)]] :when (ps q)] 1))] [(- adjacent (* 4 (- (count robots) (count ps)))) (count ps)]))]
        (first (reduce (fn [[bt bs] t] (let [s (score t)] (if (pos? (compare s bs)) [t s] [bt bs]))) [0 (score 0)] (range 1 (* (quot w (gcd w h)) h)))))
      (let [q (frequencies (for [[x y] (positions 100) :when (and (not= x (quot w 2)) (not= y (quot h 2)))] (+ (if (> x (quot w 2)) 1 0) (if (> y (quot h 2)) 2 0))))]
        (reduce * 1 (map #(get q % 0) (range 4)))))))
(assert (= 7 (solve "p=0,0 v=1,0\np=15,0 v=-1,0" true 101 103)))
(assert (= 0 (solve "p=0,0 v=0,0" false 101 103)))
