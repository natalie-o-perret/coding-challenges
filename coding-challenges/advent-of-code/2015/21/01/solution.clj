(require '[clojure.string :as str])

(defn wins? [hp damage armour [boss-hp boss-damage boss-armour]]
  (let [hit (max 1 (- damage boss-armour))
        boss-hit (max 1 (- boss-damage armour))]
    (<= (quot (+ boss-hp hit -1) hit) (quot (+ hp boss-hit -1) boss-hit))))

(defn solve [source losing?]
  (let [stats (into {} (for [line (str/split-lines source) :when (not (str/blank? line))
                             :let [[key value] (str/split line #":")]]
                         [(str/trim key) (parse-long (str/trim value))]))
        boss (mapv stats ["Hit Points" "Damage" "Armor"])
        _ (assert (and (pos? (boss 0)) (every? #(<= 0 %) (rest boss))))
        weapons [[8 4 0] [10 5 0] [25 6 0] [40 7 0] [74 8 0]]
        suits [[0 0 0] [13 0 1] [31 0 2] [53 0 3] [75 0 4] [102 0 5]]
        rings [[0 0 0] [25 1 0] [50 2 0] [100 3 0] [20 0 1] [40 0 2] [80 0 3]]
        costs (for [weapon weapons suit suits i (range 7)
                    j (range (if (zero? i) 0 (inc i)) 7)
                    :let [[cost damage armour] (mapv + weapon suit (rings i) (rings j))]
                    :when (not= (wins? 100 damage armour boss) losing?)] cost)]
    (apply (if losing? max min) costs)))

(assert (wins? 8 5 5 [12 7 2]))
(assert (wins? 100 1 100 [100 1 100]))
(assert (not (wins? 100 1 100 [101 1 100])))
(assert (= 78 (solve "Hit Points: 104\nDamage: 8\nArmor: 1\n" false)))
(assert (= 148 (solve "Hit Points: 104\nDamage: 8\nArmor: 1\n" true)))
(println (str "Clojure: " (solve (slurp "../input.txt") false)))
