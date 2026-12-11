(require '[clojure.string :as str])
(def walk-directions [[1 0] [0 1] [-1 0] [0 -1]])
(defn neg-vector [v] (mapv - v))
(defn fold-face [[r d n] direction]
  (case direction 0 [(neg-vector n) d r] 1 [r (neg-vector n) d]
        2 [n d (neg-vector r)] 3 [r n (neg-vector d)]))
(defn cube-orientations [faces]
  (let [start (first (sort faces))]
    (loop [queue (conj clojure.lang.PersistentQueue/EMPTY start) orientations {start [[1 0 0] [0 1 0] [0 0 1]]}]
      (if (empty? queue)
        (do (assert (= 6 (count orientations) (count (set (map #(nth % 2) (vals orientations)))))) orientations)
        (let [face (peek queue)
              [queue orientations] (reduce (fn [[queue orientations] direction]
                                             (let [next (mapv + face (walk-directions direction)) expected (fold-face (orientations face) direction)]
                                               (cond (not (faces next)) [queue orientations]
                                                     (orientations next) (do (assert (= expected (orientations next))) [queue orientations])
                                                     :else [(conj queue next) (assoc orientations next expected)])))
                                           [(pop queue) orientations] (range 4))]
          (recur queue orientations))))))
(defn solve [s part]
  (let [[drawing path] (str/split s #"\n\s*\n" 2)
        rows (str/split-lines drawing)
        board (into {} (for [y (range (count rows)) x (range (count (rows y))) :let [c (get-in rows [y x])] :when (not= c \space)]
                         (do (assert (#{\. \#} c)) [[x y] c])))
        x-offset (apply min (map first (keys board)))
        board (into {} (map (fn [[[x y] c]] [[(- x x-offset) y] c]) board))
        side (long (Math/sqrt (/ (count board) 6)))
        orientations (when (= part 2)
                       (assert (= (count board) (* 6 side side)))
                       (cube-orientations (set (map (fn [[x y]] [(quot x side) (quot y side)]) (keys board)))))
        start [(apply min (for [[[x y] c] board :when (and (zero? y) (= c \.))] x)) 0]
        tokens (re-seq #"\d+|[LR]" (str/trim path))
        _ (assert (= (apply str tokens) (str/trim path)))
        [position facing]
        (reduce (fn [[position facing] token]
                  (if (#{"L" "R"} token) [position (mod (+ facing (if (= token "R") 1 -1)) 4)]
                      (loop [position position facing facing steps (parse-long token)]
                        (if (zero? steps) [position facing]
                            (let [next (mapv + position (walk-directions facing))
                                  [next next-facing]
                                  (if (board next) [next facing]
                                      (if (= part 1)
                                        [(let [axis (if (even? facing) 0 1)
                                               other (- 1 axis)
                                               line (filter #(= (% other) (position other)) (keys board))]
                                           (apply (if (< facing 2) min-key max-key) #(get % axis) line)) facing]
                                        (let [[x y] position face [(quot x side) (quot y side)]
                                              [r d n] (orientations face)
                                              normal (case facing 0 r 1 d 2 (neg-vector r) 3 (neg-vector d))
                                              target (first (for [[f [_ _ z]] orientations :when (= z normal)] f))
                                              [tr td _] (orientations target)
                                              moving (neg-vector n)
                                              direction (.indexOf ^java.util.List [tr td (neg-vector tr) (neg-vector td)] moving)
                                              _ (assert (<= 0 direction 3))
                                              tangent (if (even? facing) d r)
                                              target-tangent (if (even? direction) td tr)
                                              offset (mod (if (even? facing) y x) side)
                                              offset (if (= tangent target-tangent) offset (do (assert (= tangent (neg-vector target-tangent))) (- side 1 offset)))
                                              local (case direction 0 [0 offset] 1 [offset 0] 2 [(dec side) offset] 3 [offset (dec side)])]
                                          [(mapv + (mapv #(* side %) target) local) direction])))
                                  _ (assert (board next))]
                              (if (= (board next) \#) [position facing] (recur next next-facing (dec steps))))))))
                [start 0] tokens)]
    (+ (* 1000 (inc (second position))) (* 4 (+ x-offset 1 (first position))) facing)))
