(ns puzzle (:require [clojure.string :as str]))

(defn valid? [n part]
  (let [d (str n) groups (map count (partition-by identity d))]
    (and (= 6 (count d)) (every? (fn [[a b]] (<= (int a) (int b))) (partition 2 1 d))
         (boolean (some #(if (= part 1) (>= % 2) (= % 2)) groups)))))
(defn solve [text part]
  (let [bounds (mapv #(Long/parseLong %) (str/split (str/trim text) #"-"))]
    (when-not (and (= 2 (count bounds)) (<= 100000 (bounds 0) (bounds 1) 999999)) (throw (ex-info "invalid range" {})))
    (count (filter #(valid? % part) (range (bounds 0) (inc (bounds 1)))))))
(defn check [] (and (valid? 111111 1) (not (valid? 223450 1)) (not (valid? 123789 1)) (not (valid? 111111 2)) (valid? 112233 2) (valid? 111122 2) (not (valid? 123444 2))))
