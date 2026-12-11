(require '[clojure.string :as str])
(defn gcd [a b] (if (zero? b) a (recur b (mod a b))))
(defn solve [s part]
  (let [rows (str/split-lines (str/trim s)) h (- (count rows) 2) w (- (count (first rows)) 2)
        start [(dec (.indexOf ^String (first rows) ".")) -1]
        end [(dec (.indexOf ^String (last rows) ".")) h]
        period (quot (* w h) (gcd w h))
        blizzards (for [y (range h) x (range w) :let [c (get-in rows [(inc y) (inc x)])] :when (#{\> \< \^ \v} c)]
                    [[x y] ({\> [1 0] \< [-1 0] \^ [0 -1] \v [0 1]} c)])
        blocked (mapv (fn [t] (set (map (fn [[[x y] [dx dy]]] [(mod (+ x (* dx t)) w) (mod (+ y (* dy t)) h)]) blizzards))) (range period))]
    (letfn [(trip [from to time]
              (loop [queue (conj clojure.lang.PersistentQueue/EMPTY [from time]) seen #{[from (mod time period)]}]
                (assert (seq queue) "Unreachable valley exit")
                (let [[p time] (peek queue)]
                  (if (= p to) time
                      (let [time (inc time) phase (mod time period)
                            next (for [delta [[0 0] [1 0] [-1 0] [0 1] [0 -1]]
                                       :let [[x y :as q] (mapv + p delta)]
                                       :when (and (or (= q start) (= q end) (and (<= 0 x (dec w)) (<= 0 y (dec h))))
                                                  (not ((blocked phase) q)) (not (seen [q phase])))] q)]
                        (recur (into (pop queue) (map #(vector % time) next)) (into seen (map #(vector % phase) next))))))))]
      (let [first-trip (trip start end 0)]
        (if (= part 1) first-trip (trip start end (trip end start first-trip)))))))
