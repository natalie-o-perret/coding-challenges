(ns solver (:require [clojure.string :as str] [clojure.set :as sets]))
(defn component [graph root]
  (loop [pending [root] seen #{}]
    (if-let [node (peek pending)]
      (if (seen node) (recur (pop pending) seen)
          (recur (into (pop pending) (graph node)) (conj seen node))) seen)))
(defn solve [source part]
  (let [graph (reduce (fn [g line]
                        (let [[a bs :as fields] (str/split line #" <-> " -1)
                              a (parse-long a)]
                          (assert (and (= 2 (count fields)) a (>= a 0) bs))
                          (reduce (fn [g b] (assert (and b (>= b 0)))
                                    (-> g (update a (fnil conj #{}) b) (update b (fnil conj #{}) a)))
                                  g (map parse-long (str/split bs #", " -1)))))
                      {} (str/split-lines (str/trim source)))]
    (assert (contains? graph 0))
    (if (= part 1) (count (component graph 0))
        (loop [unseen (set (keys graph)) groups 0]
          (if (empty? unseen) groups
              (recur (sets/difference unseen (component graph (first unseen))) (inc groups)))))))
