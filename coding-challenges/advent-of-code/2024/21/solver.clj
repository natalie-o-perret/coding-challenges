(require '[clojure.string :as s])
(def commands [\A \^ \v \< \>])
(defn keypad [rows] (vec (for [y (range (count rows)) x (range (count (nth rows y))) :let [c (nth (nth rows y) x)] :when (not= c \space)] [c x y])))
(defn costs [pad lower]
  (into {}
        (for [[source [a _ _]] (map-indexed vector pad)
              :let [n (* 5 (count pad))
                    d (loop [d (assoc (vec (repeat n 1000000000000000000)) (* source 5) 0)
                             remaining (set (range n))]
                        (if (empty? remaining) d
                            (let [state (apply min-key d remaining)
                                  p (quot state 5) last (mod state 5) [_ x y] (nth pad p)
                                  next (for [[c dx dy] [[\^ 0 -1] [\v 0 1] [\< -1 0] [\> 1 0]]
                                             [q [_ u v]] (map-indexed vector pad)
                                             :when (and (= u (+ x dx)) (= v (+ y dy)))]
                                         [(+ (* q 5) (.indexOf commands c))
                                          (+' (d state) (lower [(nth commands last) c]))])]
                              (recur (reduce (fn [d [v cost]] (update d v min cost)) d next)
                                     (disj remaining state)))))]
              [target [b _ _]] (map-indexed vector pad)]
          [[a b] (apply min (for [k (range 5)]
                              (+' (d (+ (* target 5) k)) (lower [(nth commands k) \A]))))])))
(defn solve [text depth]
  (let [lower (nth (iterate #(costs (keypad [" ^A" "<v>"]) %) (into {} (for [a commands b commands] [[a b] 1]))) depth)
        numeric (costs (keypad ["789" "456" "123" " 0A"]) lower)]
    (reduce +' 0 (for [code (s/split-lines (s/trim text))]
                   (do (assert (re-matches #"[0-9]+A" code))
                       (*' (bigint (subs code 0 (dec (count code))))
                           (reduce +' 0 (map numeric (partition 2 1 (str "A" code))))))))))
