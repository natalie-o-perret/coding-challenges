(ns aoc2019.day14 (:require [clojure.string :as str]))
(defn chemical [term]
  (let [m (re-matches #"\s*([1-9]\d*) ([A-Z]+)\s*" term)]
    (assert m "Invalid chemical") [(nth m 2) (bigint (nth m 1))]))
(defn parse [text]
  (let [r (reduce (fn [r line]
                    (let [sides (str/split (str/trim line) #" => ")
                          _ (assert (= 2 (count sides)))
                          [name amount] (chemical (second sides))]
                      (assert (and (not= name "ORE") (not (contains? r name))))
                      (assoc r name [amount (mapv chemical (str/split (first sides) #", "))])))
                  {} (remove str/blank? (str/split-lines text)))]
    (letfn [(visit [name active]
              (when (not= name "ORE")
                (assert (and (contains? r name) (not (contains? active name))) "Cyclic or missing reaction")
                (doseq [[ingredient _] (second (r name))] (visit ingredient (conj active name)))))]
      (visit "FUEL" #{})) r))
(defn ore [r fuel]
  (assert (not (neg? fuel)))
  (let [surplus (atom {})]
    (letfn [(need [name amount]
              (if (= name "ORE") amount
                  (let [available (get @surplus name 0N) used (min amount available)
                        amount (- amount used) [batch inputs] (r name)
                        batches (quot (+ amount batch -1) batch)]
                    (swap! surplus assoc name (+ (- available used) (- (*' batches batch) amount)))
                    (reduce +' 0N (map (fn [[ingredient count]] (need ingredient (*' count batches))) inputs)))))]
      (need "FUEL" fuel))))
(defn maximum-fuel [r budget]
  (assert (not (neg? budget)))
  (let [high (loop [h 1N] (if (<= (ore r h) budget) (recur (*' h 2)) h))]
    (loop [lo 0N hi high]
      (if (= (inc lo) hi) lo
          (let [mid (quot (+ lo hi) 2)]
            (if (<= (ore r mid) budget) (recur mid hi) (recur lo mid)))))))
(defn solve [text part] (let [r (parse text)] (if (= part 1) (ore r 1) (maximum-fuel r 1000000000000))))
(defn self-test []
  (let [r (parse "10 ORE => 10 A\n1 ORE => 1 B\n7 A, 1 B => 1 C\n7 A, 1 C => 1 D\n7 A, 1 D => 1 E\n7 A, 1 E => 1 FUEL")
        s (parse "3 ORE => 2 A\n3 A => 1 FUEL")]
    (assert (= 31 (ore r 1))) (assert (= 62 (ore r 2)))
    (assert (= 9 (ore s 2))) (assert (= 2 (maximum-fuel s 9))) (assert (= 0 (maximum-fuel s 0)))))
