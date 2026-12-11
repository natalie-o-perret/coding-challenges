(ns solution (:require [clojure.string :as str]))

(defn parse [source]
  (mapv (fn [line]
          (let [match (re-matches #"\S+ can fly (\d+) km/s for (\d+) seconds, but then must rest for (\d+) seconds\." (str/trim line))]
            (when-not match (throw (ex-info "Invalid reindeer" {})))
            (mapv parse-long (rest match))))
        (remove str/blank? (str/split-lines source))))

(defn distance [[speed flying resting] seconds]
  (* speed (+ (* (quot seconds (+ flying resting)) flying)
              (min flying (mod seconds (+ flying resting))))))

(defn race-points [racers seconds]
  (when (or (neg? seconds) (empty? racers)
            (some (fn [[s f r]] (or (neg? s) (<= f 0) (neg? r))) racers))
    (throw (ex-info "Invalid race" {})))
  (reduce (fn [points second]
            (let [distances (mapv #(distance % second) racers)
                  lead (apply max distances)]
              (mapv (fn [point travelled] (+ point (if (= travelled lead) 1 0))) points distances)))
          (vec (repeat (count racers) 0))
          (range 1 (inc seconds))))

(def sample (parse "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds."))
(assert (= [312 689] (race-points sample 1000)))
(assert (= [945 1564] (race-points sample 2503)))
(assert (= [0 0] (race-points sample 0)))
(assert (= [5 5] (race-points [[2 1 1] [2 1 1]] 5)))
(doseq [[racers seconds] [[[] 1] [sample -1] [[[1 0 1]] 1]]]
  (assert (try (race-points racers seconds) false
               (catch clojure.lang.ExceptionInfo _ true))))

(println (str "Clojure: " (apply max (race-points (parse (slurp "../input.txt")) 2503))))
