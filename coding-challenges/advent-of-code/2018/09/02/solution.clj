(require '[clojure.string :as str])

(defn high-score [players last-marble]
  (assert (and (pos? players) (not (neg? last-marble))))
  (let [before (int-array (inc last-marble))
        after (int-array (inc last-marble))
        scores (long-array players)]
    (loop [marble 1 current 0]
      (if (> marble last-marble)
        (reduce max 0 scores)
        (if (zero? (mod marble 23))
          (let [removed (loop [i 0 c current] (if (= i 7) c (recur (inc i) (aget before c))))
                left (aget before removed) right (aget after removed)
                player (mod (dec marble) players)]
            (aset-long scores player (+ (aget scores player) marble removed))
            (aset-int after left right)
            (aset-int before right left)
            (recur (inc marble) right))
          (let [left (aget after current) right (aget after left)]
            (aset-int before marble left)
            (aset-int after marble right)
            (aset-int after left marble)
            (aset-int before right marble)
            (recur (inc marble) marble)))))))

(defn solve [source]
  (let [[_ p n] (or (re-matches #"(\d+) players; last marble is worth (\d+) points" (str/trim source))
                    (throw (ex-info "Invalid marble game" {})))
        players (Integer/parseInt p) last-marble (* 100 (Integer/parseInt n))]
    (when-not (pos? players) (throw (ex-info "Players must be positive" {})))
    (high-score players last-marble)))

(assert (= 32 (high-score 9 25)))
(assert (= 8317 (high-score 10 1618)))
(assert (= 146373 (high-score 13 7999)))
(assert (= 22563 (solve "9 players; last marble is worth 25 points")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
