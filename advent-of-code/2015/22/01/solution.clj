(require '[clojure.string :as str])

(defn effects [[hp mana boss shield poison recharge]]
  [hp (+ mana (if (pos? recharge) 101 0)) (- boss (if (pos? poison) 3 0))
   (max 0 (dec shield)) (max 0 (dec poison)) (max 0 (dec recharge))])

(defn successors [spent [hp mana boss shield poison recharge :as state] damage]
  (for [[spell cost] (map-indexed vector [53 73 113 173 229])
        :when (and (>= mana cost)
                   (not (or (and (= spell 2) (pos? shield))
                            (and (= spell 3) (pos? poison))
                            (and (= spell 4) (pos? recharge)))))
        :let [cast [(+ hp (if (= spell 1) 2 0)) (- mana cost)
                    (- boss (case spell 0 4 1 2 0))
                    (if (= spell 2) 6 shield) (if (= spell 3) 6 poison) (if (= spell 4) 5 recharge)]
              tick (if (pos? (cast 2)) (effects cast) cast)
              next (if (pos? (tick 2))
                     (update tick 0 - (max 1 (- damage (if (pos? (tick 3)) 7 0)))) tick)]
        :when (pos? (next 0))]
    (into [(+ spent cost)] next)))

(defn least-mana [boss damage hard? hp mana]
  (loop [queue (sorted-set [0 hp mana boss 0 0 0]) seen {}]
    (if (empty? queue) -1
        (let [[spent & values :as node] (first queue)
              state (vec values) queue (disj queue node)]
          (cond
            (<= (get seen state (inc spent)) spent) (recur queue seen)
            (<= (state 2) 0) spent
            :else
            (let [seen (assoc seen state spent)
                  player (update state 0 - (if hard? 1 0))]
              (if (<= (player 0) 0) (recur queue seen)
                  (let [tick (effects player)]
                    (if (<= (tick 2) 0) spent
                  ;; A generated win is only final when removed at minimum cost.
                        (recur (into queue (successors spent tick damage)) seen))))))))))

(defn solve [source hard?]
  (let [stats (into {} (for [line (str/split-lines source) :when (not (str/blank? line))
                             :let [[key value] (str/split line #":")]]
                         [(str/trim key) (parse-long (str/trim value))]))
        hp (stats "Hit Points") damage (stats "Damage")]
    (assert (and (pos? hp) (<= 0 damage)))
    (least-mana hp damage hard? 50 500)))

(assert (= [10 101 6 0 0 0] (effects [10 0 9 1 1 1])))
(assert (= 226 (least-mana 13 8 false 10 250)))
(assert (= 641 (least-mana 14 8 false 10 250)))
(assert (= 53 (least-mana 4 100 false 1 53)))
(assert (= -1 (least-mana 1 8 true 1 500)))
(assert (= 953 (solve "Hit Points: 55\nDamage: 8\n" false)))
(assert (= 1289 (solve "Hit Points: 55\nDamage: 8\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
