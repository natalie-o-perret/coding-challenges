(ns aoc2017.day24 (:require [clojure.string :as str]))
(defn bridges [source]
  (let [components (mapv (fn [line] (let [parts (str/split (str/trim line) #"/" -1) values (mapv parse-long parts)]
                                      (assert (and (= 2 (count values)) (every? #(and (some? %) (>= % 0)) values))) values)) (remove str/blank? (str/split-lines source)))]
    (letfn [(visit [port used]
              (reduce (fn [[strongest longest] [i [a b]]]
                        (if (or (used i) (not (or (= a port) (= b port)))) [strongest longest]
                            (let [[strength [length long-strength]] (visit (if (= a port) b a) (conj used i))
                                  candidate [(inc length) (+ a b long-strength)]]
                              [(max strongest (+ a b strength)) (if (pos? (compare candidate longest)) candidate longest)])))
                      [0 [0 0]] (map-indexed vector components)))]
      (let [[strongest [_ longest]] (visit 0 #{})] [strongest longest]))))
