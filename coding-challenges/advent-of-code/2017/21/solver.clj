(ns aoc2017.day21 (:require [clojure.string :as str]))
(defn pattern [text]
  (let [rows (str/split text #"/") n (count rows)]
    (assert (and (<= 2 n 4) (every? #(and (= n (count %)) (every? #{\. \#} %)) rows))) rows))
(defn variants [rows]
  (mapcat (fn [r] [r (mapv str/reverse r)]) (take 4 (iterate (fn [r] (mapv (fn [y] (apply str (map #(get-in r [(- (count r) 1 %) y]) (range (count r))))) (range (count r)))) rows))))
(defn count-pixels [source iterations]
  (assert (>= iterations 0))
  (let [rules (reduce (fn [rules line]
                        (let [pair (str/split (str/trim line) #" => ") _ (assert (= 2 (count pair)))
                              [left right] (mapv pattern pair)]
                          (assert (and (<= (count left) 3) (= (inc (count left)) (count right))))
                          (reduce (fn [r key] (assert (or (not (contains? r key)) (= (r key) right)) "Conflicting symmetric rules") (assoc r key right)) rules (variants left)))) {} (remove str/blank? (str/split-lines source)))
        enhance (fn [rows]
                  (let [n (count rows) b (if (even? n) 2 3)]
                    (vec (mapcat (fn [y]
                                   (let [blocks (mapv (fn [x] (let [key (mapv #(subs % x (+ x b)) (subvec rows y (+ y b)))] (or (rules key) (throw (ex-info "Missing rule" {}))))) (range 0 n b))]
                                     (mapv (fn [dy] (apply str (map #(nth % dy) blocks))) (range (inc b))))) (range 0 n b)))))
        cache (atom {})]
    (letfn [(visit [rows remaining]
              (if-let [answer (get @cache [rows remaining])] answer
                      (let [image (nth (iterate enhance rows) (min remaining 3))
                            answer (if (<= remaining 3) (count (filter #{\#} (apply str image)))
                                       (reduce + (for [y (range 0 9 3) x (range 0 9 3)] (visit (mapv #(subs % x (+ x 3)) (subvec image y (+ y 3))) (- remaining 3)))))]
                        (swap! cache assoc [rows remaining] answer) answer)))]
      (visit [".#." "..#" "###"] iterations))))
