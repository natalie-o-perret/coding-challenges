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

(defn winning-distance [racers seconds]
  (when (or (neg? seconds) (empty? racers)
            (some (fn [[s f r]] (or (neg? s) (<= f 0) (neg? r))) racers))
    (throw (ex-info "Invalid race" {})))
  (apply max (map #(distance % seconds) racers)))

(def sample (parse "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds."))
(assert (= 1120 (winning-distance sample 1000)))
(assert (= 2660 (winning-distance sample 2503)))
(assert (= 0 (winning-distance sample 0)))
(assert (= 140 (distance (first sample) 10) (distance (first sample) 137)))
(assert (= 6 (winning-distance [[2 1 0]] 3)))
(doseq [[racers seconds] [[[] 1] [sample -1] [[[1 0 1]] 1]]]
  (assert (try (winning-distance racers seconds) false
               (catch clojure.lang.ExceptionInfo _ true))))

(println (str "Clojure: " (winning-distance (parse (slurp "../input.txt")) 2503)))
