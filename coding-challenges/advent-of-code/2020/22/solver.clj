(require '[clojure.string :as str])

(defn game [left right recursive?]
  (loop [left (vec left) right (vec right) seen #{}]
    (cond
      (empty? left) [2 right]
      (empty? right) [1 left]
      (contains? seen [left right]) (if recursive? [1 left] (throw (ex-info "Non-terminating ordinary combat" {})))
      :else
      (let [a (first left) b (first right) l (subvec left 1) r (subvec right 1)
            winner (if (and recursive? (<= a (count l)) (<= b (count r)))
                     (first (game (subvec l 0 a) (subvec r 0 b) true)) (if (> a b) 1 2))]
        (recur (if (= winner 1) (conj l a b) l) (if (= winner 2) (conj r b a) r) (conj seen [left right]))))))

(defn solve [source part]
  (let [blocks (str/split (str/trim (str/replace source "\r\n" "\n")) #"\n\n" -1)
        _ (when-not (= 2 (count blocks)) (throw (ex-info "Expected two players" {})))
        decks (mapv (fn [player block]
                      (let [lines (str/split-lines block)]
                        (when (or (< (count lines) 2) (not= (first lines) (str "Player " player ":"))) (throw (ex-info "Invalid player" {})))
                        (mapv (fn [s] (when-not (re-matches #"[0-9]+" s) (throw (ex-info "Invalid card" {})))
                                (let [n (Long/parseLong s)] (when-not (pos? n) (throw (ex-info "Invalid card" {}))) n)) (rest lines)))) [1 2] blocks)
        cards (apply concat decks)]
    (when-not (= (count cards) (count (set cards))) (throw (ex-info "Duplicate card" {})))
    (str (reduce +' (map-indexed (fn [i card] (*' (inc i) card)) (reverse (second (game (first decks) (second decks) (= part 2)))))))))

(defn check-self []
  (let [text "Player 1:\n9\n2\n6\n3\n1\n\nPlayer 2:\n5\n8\n4\n7\n10"]
    (assert (= "306" (solve text 1)))
    (assert (= "291" (solve text 2))))
  (assert (= 1 (first (game [43 19] [2 29 14] true)))))
