(ns puzzle (:require [clojure.string :as str]))

(defn ancestors [tree start]
  (loop [node start seen #{start} path []]
    (if-let [parent (tree node)]
      (do (when (seen parent) (throw (ex-info "orbit cycle" {}))) (recur parent (conj seen parent) (conj path parent)))
      path)))
(defn solve [text part]
  (let [tree (reduce (fn [m line]
                       (let [pair (str/split line #"\)" -1)]
                         (when-not (and (= 2 (count pair)) (every? seq pair) (not (contains? m (pair 1)))) (throw (ex-info "invalid orbit" {})))
                         (assoc m (pair 1) (pair 0)))) {} (remove str/blank? (str/split text #"\s+")))]
    (if (= part 1) (reduce + (map #(count (ancestors tree %)) (keys tree)))
        (do
          (when-not (and (tree "YOU") (tree "SAN")) (throw (ex-info "missing endpoints" {})))
          (let [a (zipmap (ancestors tree "YOU") (range))]
            (apply min (keep-indexed (fn [j n] (when-let [i (a n)] (+ i j))) (ancestors tree "SAN"))))))))
(defn check [] (let [s "COM)B B)C C)D D)E E)F B)G G)H D)I E)J J)K K)L"] (and (= 42 (solve s 1)) (= 4 (solve (str s " K)YOU I)SAN") 2)))))
