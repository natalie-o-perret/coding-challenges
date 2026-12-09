(require '[clojure.string :as str])

(defn solve [text part]
  (let [rules
        (reduce (fn [rules line]
                  (let [m (re-matches #"([a-z]+ [a-z]+) bags contain (.+)\." line)]
                    (assert m "invalid rule")
                    (let [[_ outer contents] m]
                      (assert (not (contains? rules outer)) "duplicate rule")
                      (assoc rules outer
                             (if (= contents "no other bags") []
                                 (mapv (fn [item]
                                         (let [c (re-matches #"([1-9][0-9]*) ([a-z]+ [a-z]+) bags?" item)]
                                           (assert c "invalid contained bag")
                                           [(nth c 2) (bigint (nth c 1))])) (str/split contents #", ")))))))
                {} (str/split-lines text))
        memo (atom {})]
    (assert (contains? rules "shiny gold") "missing shiny gold rule")
    (letfn [(visit [colour active]
              (if-some [v (get @memo colour)] v
                       (do
                         (assert (not (active colour)) "cyclic rules")
                         (assert (contains? rules colour) "undefined colour")
                         (let [children (mapv (fn [[c n]] [c n (visit c (conj active colour))]) (rules colour))
                               value (if (= part 2) (reduce +' 0 (map (fn [[_ n v]] (*' n (inc v))) children))
                                         (if (some (fn [[c _ v]] (or (= c "shiny gold") (pos? v))) children) 1 0))]
                           (swap! memo assoc colour value)
                           value))))]
      (doseq [c (keys rules)] (visit c #{}))
      (if (= part 2) (@memo "shiny gold") (reduce + (vals (dissoc @memo "shiny gold")))))))
