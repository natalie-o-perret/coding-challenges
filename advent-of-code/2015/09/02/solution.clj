(ns solution
  (:require [clojure.string :as str]))

(defn longest-route [source]
  (let [edges (reduce (fn [graph line]
                        (if-let [[_ start finish text] (re-matches #"(\S+) to (\S+) = ([0-9]+)" (str/trim line))]
                          (let [distance (Long/parseLong text)]
                            (assoc graph [start finish] distance [finish start] distance))
                          (throw (ex-info "Invalid route" {}))))
                      {} (remove str/blank? (str/split-lines source)))
        cities (set (mapcat identity (keys edges)))
        best (fn [values] (when (seq values) (reduce max values)))]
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

(assert (= 982 (longest-route "London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141")))
(assert (= 18 (longest-route "A to B = 9\nA to C = 9\nB to C = 1")))
(assert (= 5 (longest-route "A to B = 0\nB to C = 5")))
(assert (= 0 (longest-route "A to B = 0")))
(doseq [invalid ["" "A to B = 1\nC to D = 2" "A to B = -1" "A B 1"]]
  (assert (try (longest-route invalid) false (catch clojure.lang.ExceptionInfo _ true))))

(println (str "Clojure: " (longest-route (slurp "../input.txt"))))
