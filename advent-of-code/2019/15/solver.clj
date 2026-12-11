(load-file "../../intcode.clj")
(ns aoc2019.day15 (:require [aoc2019.intcode :as ic]))
(def directions [[0 -1] [0 1] [-1 0] [1 0]])
(defn move [vm command]
  (let [[vm event status] (ic/run (ic/enqueue vm [command]))]
    (assert (and (= event :output) (#{0 1 2} status)) "Invalid droid response")
    (let [[vm event _] (ic/run vm)] (assert (= event :blocked) "Droid did not wait for command") [vm status])))
(defn explore [program]
  (loop [queue (conj clojure.lang.PersistentQueue/EMPTY [[0 0] (ic/machine program) 0]) tiles {[0 0] 1} oxygen nil distance nil]
    (if (empty? queue) (do (assert oxygen "No oxygen system") [tiles oxygen distance])
        (let [[p vm steps] (peek queue)
              [queue tiles oxygen distance]
              (reduce (fn [[queue tiles oxygen distance] k]
                        (let [p (mapv + p (directions k))]
                          (if (contains? tiles p) [queue tiles oxygen distance]
                              (let [[next status] (move vm (inc k))]
                                (when (= status 2) (assert (nil? oxygen) "Multiple oxygen systems"))
                                [(if (pos? status) (conj queue [p next (inc steps)]) queue)
                                 (assoc tiles p status) (if (= status 2) p oxygen) (if (= status 2) (inc steps) distance)]))))
                      [(pop queue) tiles oxygen distance] (range 4))]
          (recur queue tiles oxygen distance)))))
(defn fill [tiles oxygen]
  (loop [queue (conj clojure.lang.PersistentQueue/EMPTY [oxygen 0]) seen #{oxygen} longest 0]
    (if (empty? queue) longest
        (let [[p steps] (peek queue)
              neighbours (for [d directions :let [q (mapv + p d)] :when (and (pos? (get tiles q 0)) (not (seen q)))] q)]
          (recur (into (pop queue) (map #(vector % (inc steps)) neighbours)) (into seen neighbours) (max longest steps))))))
(defn solve [text part] (let [[tiles oxygen distance] (explore (ic/parse text))] (if (= part 1) distance (fill tiles oxygen))))
(defn self-test []
  (let [[tiles oxygen distance] (explore [3 200 1008 201 0 202 1005 202 21 1008 200 2 202 1005 202 42 104 0 1105 1 0 1008 200 1 202 1005 202 33 104 0 1105 1 0 1101 1 0 201 104 2 1105 1 0 1101 0 0 201 104 1 1105 1 0])]
    (assert (= 1 distance)) (assert (= [0 -1] oxygen)) (assert (= 8 (count tiles))) (assert (= 1 (fill tiles oxygen))))
  (assert (= 2 (fill {[0 0] 2 [1 0] 1 [2 0] 1 [1 1] 1} [0 0]))))
