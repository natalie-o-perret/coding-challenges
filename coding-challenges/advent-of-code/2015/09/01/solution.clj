(ns solution
  (:require [clojure.string :as str]))

(defn shortest-route [source]
  (let [edges (reduce (fn [graph line]
                        (if-let [[_ start finish text] (re-matches #"(\S+) to (\S+) = ([0-9]+)" (str/trim line))]
                          (let [distance (Long/parseLong text)]
                            (assoc graph [start finish] distance [finish start] distance))
                          (throw (ex-info "Invalid route" {}))))
                      {} (remove str/blank? (str/split-lines source)))
        cities (set (mapcat identity (keys edges)))
        best (fn [values] (when (seq values) (reduce min values)))]
    (letfn [(walk [current remaining]
              (if (empty? remaining)
                0
                (best (keep (fn [next]
                              (when-some [distance (get edges [current next])]
                                (when-some [rest (walk next (disj remaining next))]
                                  (+ distance rest))))
                            remaining))))]
      (or (best (keep #(walk % (disj cities %)) cities))
          (throw (ex-info "No full route" {}))))))

(assert (= 605 (shortest-route "London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141")))
(assert (= 2 (shortest-route "A to B = 1\nA to C = 1\nB to C = 9")))
(assert (= 5 (shortest-route "A to B = 0\nB to C = 5")))
(assert (= 0 (shortest-route "A to B = 0")))
(doseq [invalid ["" "A to B = 1\nC to D = 2" "A to B = -1" "A B 1"]]
  (assert (try (shortest-route invalid) false (catch clojure.lang.ExceptionInfo _ true))))

(println (str "Clojure: " (shortest-route (slurp "../input.txt"))))
