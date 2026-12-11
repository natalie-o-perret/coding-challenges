(ns solver (:require [clojure.string :as str]))
(defn dance [source size rounds]
  (let [[positions labels]
        (reduce (fn [[p l] move]
                  (let [args (subs move 1)]
                    (case (first move)
                      \s (let [n (parse-long args) _ (assert (and n (>= n 0))) k (mod n size)]
                           [(vec (concat (subvec p (- size k)) (subvec p 0 (- size k)))) l])
                      \x (let [[a b :as pair] (mapv parse-long (str/split args #"/" -1))]
                           (assert (and (= 2 (count pair)) a b (<= 0 a (dec size)) (<= 0 b (dec size))))
                           [(assoc p a (p b) b (p a)) l])
                      \p (let [[a b :as pair] (str/split args #"/" -1)
                               _ (assert (and (= 2 (count pair)) (= 1 (count a) (count b))))
                               a (- (int (first a)) 97) b (- (int (first b)) 97)]
                           (assert (and (<= 0 a (dec size)) (<= 0 b (dec size))))
                           [p (mapv #(cond (= % a) b (= % b) a :else %) l)])
                      (throw (ex-info "invalid dance move" {})))))
                [(vec (range size)) (vec (range size))] (str/split (str/trim source) #"," -1))
        power (fn [p index]
                (let [cycle (vec (cons index (take-while #(not= % index) (rest (iterate p index)))))]
                  (cycle (mod rounds (count cycle)))))]
    (apply str (map #(char (+ 97 (power labels (power positions %)))) (range size)))))
(defn solve [source part] (dance source 16 (if (= part 1) 1 1000000000)))
