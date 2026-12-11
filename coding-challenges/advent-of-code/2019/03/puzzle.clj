(ns puzzle (:require [clojure.string :as str] [clojure.set :as set]))

(defn trace-wire [line]
  (first
   (reduce
    (fn [[seen [x y] steps] token]
      (when-not (re-matches #"[UDLR][0-9]+" token) (throw (ex-info "invalid wire segment" {})))
      (let [[dx dy] ({\U [0 1] \D [0 -1] \L [-1 0] \R [1 0]} (first token)) n (Long/parseLong (subs token 1))]
        (loop [i 0 seen seen x x y y steps steps]
          (if (= i n) [seen [x y] steps]
              (let [p [(+ x dx) (+ y dy)] s (inc steps)]
                (recur (inc i) (if (or (= p [0 0]) (contains? seen p)) seen (assoc seen p s)) (p 0) (p 1) s))))))
    [{} [0 0] 0] (str/split line #","))))

(defn solve [text part]
  (let [lines (str/split-lines (str/trim text))]
    (when-not (= 2 (count lines)) (throw (ex-info "expected two wires" {})))
    (let [[a b] (map trace-wire lines)]
      (apply min (for [[x y :as p] (set/intersection (set (keys a)) (set (keys b)))]
                   (if (= part 1) (+ (abs x) (abs y)) (+ (a p) (b p))))))))
(defn check [] (and (= 6 (solve "R8,U5,L5,D3\nU7,R6,D4,L4" 1)) (= 30 (solve "R8,U5,L5,D3\nU7,R6,D4,L4" 2)) (= 1 ((trace-wire "R2,L2,R2") [1 0]))))
