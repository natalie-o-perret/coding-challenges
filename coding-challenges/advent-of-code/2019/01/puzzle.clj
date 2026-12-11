(ns puzzle (:require [clojure.string :as str]))

(defn fuel [mass part]
  (when (neg? mass) (throw (ex-info "negative mass" {})))
  (let [initial (- (quot mass 3) 2)]
    (if (= part 1) initial
        (loop [f (max 0 initial) total 0]
          (if (zero? f) total
              (recur (max 0 (- (quot f 3) 2)) (+' total f)))))))

(defn solve [text part]
  (reduce +' 0 (map #(fuel (Long/parseLong %) part) (remove str/blank? (str/split text #"\s+")))))

(defn check [] (and (= 34241 (solve "12 14 1969 100756" 1)) (= 51316 (solve "12 14 1969 100756" 2)) (= 0 (solve "0 2" 2)) (= -2 (solve "2" 1))))
