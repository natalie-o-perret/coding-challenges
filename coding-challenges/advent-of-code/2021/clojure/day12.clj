(ns aoc2021.day12 (:require [aoc2021.util :as u] [clojure.string :as str]))
(defn solve [s part]
  (let [graph (reduce (fn [g line]
                        (let [[_ a b] (re-matches #"([A-Za-z]+)-([A-Za-z]+)" line)]
                          (when-not a (u/fail "Invalid cave edge"))
                          (-> g (update a (fnil conj #{}) b) (update b (fnil conj #{}) a)))) {} (u/lines s))
        _ (when-not (and (graph "start") (graph "end")) (u/fail "Missing cave endpoint"))
        next-states (fn [[node visited twice]]
                      (if (= node "end") []
                          (for [n (graph node) :when (not= n "start")
                                :let [small (= n (str/lower-case n)) seen (contains? visited n)]
                                :when (or (not small) (not seen) (not twice))]
                            [n (if small (conj visited n) visited) (or twice (and small seen))])))
        start ["start" #{"start"} (= part 1)]
        states (loop [todo [start] states {}]
                 (if-let [state (peek todo)]
                   (if (contains? states state) (recur (pop todo) states)
                       (let [ns (vec (next-states state))] (recur (into (pop todo) ns) (assoc states state ns)))) states))
        reverse-edges (reduce-kv (fn [r a bs] (reduce #(update %1 %2 (fnil conj []) a) r bs)) {} states)
        productive (loop [todo (vec (filter #(= "end" (first %)) (keys states))) seen #{}]
                     (if-let [state (peek todo)]
                       (if (seen state) (recur (pop todo) seen)
                           (recur (into (pop todo) (reverse-edges state)) (conj seen state))) seen))
        memo (atom {})]
    (letfn [(paths [state active]
              (cond (not (productive state)) 0N
                    (= "end" (first state)) 1N
                    (active state) (u/fail "Unbounded big-cave cycle can reach end")
                    (contains? @memo state) (@memo state)
                    :else (let [n (reduce +' 0N (map #(paths % (conj active state)) (states state)))]
                            (swap! memo assoc state n) n)))]
      (paths start #{}))))
(defn check []
  (let [s "start-A\nstart-b\nA-c\nA-b\nb-d\nA-end\nb-end"]
    (assert (= 10 (solve s 1))) (assert (= 36 (solve s 2))))
  (assert (= 1 (solve "start-A\nA-B\nstart-end" 1)))
  (assert (try (solve "start-A\nA-B\nB-end" 1) false (catch clojure.lang.ExceptionInfo _ true))))
