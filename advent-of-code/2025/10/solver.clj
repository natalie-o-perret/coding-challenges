(ns factory (:require [clojure.string :as str]))

(def sample "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}")
(defn require! [ok message] (when-not ok (throw (ex-info message {}))))
(defn numbers [token] (mapv #(Long/parseLong %) (str/split (subs token 1 (dec (count token))) #",")))
(defn parse-machine [line]
  (let [tokens (str/split (str/trim line) #"\s+")]
    (require! (and (<= 3 (count tokens) 22) (re-matches #"\[[.#]+\]" (first tokens))) "invalid machine")
    (let [lights (mapv #(if (= % \#) 1 0) (subs (first tokens) 1 (dec (count (first tokens))))) n (count lights)
          _ (require! (<= n 60) "light bound")
          buttons (mapv (fn [token]
                          (require! (re-matches #"\([0-9]+(,[0-9]+)*\)" token) "invalid button")
                          (let [indexes (numbers token)]
                            (require! (and (every? #(< % n) indexes) (= (count indexes) (count (distinct indexes)))) "invalid indexes")
                            (mapv #(if (contains? (set indexes) %) 1 0) (range n))))
                        (subvec tokens 1 (dec (count tokens))))]
      (require! (re-matches #"\{[0-9]+(,[0-9]+)*\}" (peek tokens)) "invalid joltage")
      (let [target (numbers (peek tokens))]
        (require! (and (= n (count target)) (every? #(<= % 1000000000) target)) "joltage dimensions or bounds")
        [lights buttons target]))))
(defn parity [state] (mapv #(mod % 2) state))
(defn minimum [[lights buttons target] joltage]
  ;; shortcut: subsets are exponential in buttons, use another exact search above 20.
  (let [states (reduce (fn [states button]
                         (reduce (fn [next [state cost]]
                                   (update next (mapv + state button) #(min (or % (inc cost)) (inc cost))))
                                 states states))
                       {(vec (repeat (count lights) 0)) 0} buttons)
        groups (group-by (comp parity first) states)]
    (if-not joltage
      (if-let [choices (get groups lights)] (apply min (map second choices)) -1)
      (let [memo (atom {})]
        (letfn [(search [goal]
                  (if (every? zero? goal) 0
                      (if-let [entry (find @memo goal)] (val entry)
                              (let [values (for [[state cost] (get groups (parity goal))
                                                 :when (every? true? (map <= state goal))
                                                 :let [rest (search (mapv #(quot (- %1 %2) 2) goal state))]
                                                 :when (>= rest 0)] (+ cost (* 2 rest)))
                                    best (if (seq values) (apply min values) -1)]
                                (swap! memo assoc goal best) best))))]
          (search target))))))
(defn solve [source joltage]
  (let [lines (str/split-lines (str/trim source))]
    (require! (<= 1 (count lines) 10000) "machine count bound")
    (reduce + (map (fn [line] (let [result (minimum (parse-machine line) joltage)]
                                (require! (>= result 0) "infeasible machine") result)) lines))))
(defn self-test []
  (assert (= [7 33] [(solve sample false) (solve sample true)]))
  (assert (= 1000000000 (solve "[##] (0) (1) (0,1) {1000000000,1000000000}" true)))
  (assert (= 0 (solve "[.] (0) (0) {0}" true)))
  (assert (= -1 (minimum (parse-machine "[##] (0,1) {1,2}") true)))
  (assert (= -1 (minimum (parse-machine "[.#] (0) {0,0}") false)))
  (assert (= 7 (solve "[#] (0) (0) (0) {7}" true))))
