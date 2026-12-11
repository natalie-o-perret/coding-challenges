(ns solution
  (:require [clojure.string :as str]))

(defn solve [source]
  (let [lights (int-array 1000000)]
    (doseq [line (remove str/blank? (map str/trim (str/split-lines source)))]
      (let [[_ operation sx1 sy1 sx2 sy2]
            (or (re-matches #"(turn on|turn off|toggle) ([0-9]+),([0-9]+) through ([0-9]+),([0-9]+)" line)
                (throw (ex-info "Invalid instruction" {:line line})))
            [x1 y1 x2 y2] (mapv #(Integer/parseInt %) [sx1 sy1 sx2 sy2])]
        (when-not (and (<= 0 x1 x2 999) (<= 0 y1 y2 999))
          (throw (ex-info "Invalid rectangle" {:line line})))
        (doseq [y (range y1 (inc y2))
                x (range x1 (inc x2))]
          (let [i (+ (* y 1000) x)
                value (aget lights i)]
            (aset-int lights i (case operation
                                 "turn on" (inc value)
                                 "turn off" (max 0 (dec value))
                                 "toggle" (+ value 2)))))))
    (areduce lights i total 0 (+ total (aget lights i)))))

(assert (= 1 (solve "turn on 0,0 through 0,0")))
(assert (= 2000000 (solve "toggle 0,0 through 999,999")))
(assert (= 0 (solve "turn off 0,0 through 999,999")))
(assert (= 0 (solve "turn on 999,999 through 999,999\nturn off 999,999 through 999,999\nturn off 999,999 through 999,999")))
(assert (= 0 (solve "")))

(println (str "Clojure: " (solve (slurp "../input.txt"))))
