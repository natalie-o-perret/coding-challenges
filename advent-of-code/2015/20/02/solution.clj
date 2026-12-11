(ns solution (:require [clojure.string :as str]))

(defn parse [text]
  (let [text (str/trim text)]
    (when-not (re-matches #"[0-9]+" text)
      (throw (ex-info "Expected one positive integer" {})))
    (let [value (Long/parseLong text)]
      (when-not (pos? value) (throw (ex-info "Target must be positive" {})))
      value)))

(defn sieve [limit factor cap]
  (let [houses (long-array (inc limit))]
    (doseq [elf (range 1 (inc limit))
            house (range elf (inc (if (zero? cap) limit (min limit (* elf cap)))) elf)]
      (aset-long houses house (+ (aget houses house) (* factor elf))))
    houses))

(defn solve [target factor cap]
  (when-not (pos? target) (throw (ex-info "Target must be positive" {})))
  ;; The house's own elf guarantees a result within this bound.
  (let [bound (inc (quot (dec target) factor))
        houses (sieve bound factor cap)]
    (first (filter #(>= (aget houses %) target) (range 1 (inc bound))))))

(assert (= 8 (solve 150 10 0) (solve 150 11 50)))
(doseq [[factor cap] [[10 0] [11 50]]]
  (let [houses (sieve 100 factor cap)]
    (doseq [house (range 1 101)]
      (assert (= (aget houses house)
                 (* factor (reduce + (filter #(and (zero? (mod house %))
                                                   (or (zero? cap) (<= (quot house %) cap)))
                                             (range 1 (inc house))))))))
    (doseq [target [1 factor (inc factor) 149 150 151 910 1001]]
      (assert (= (solve target factor cap)
                 (first (filter #(>= (aget houses %) target) (range 1 101))))))))
(assert (= 781 (aget (sieve 51 11 50) 51)))
(assert (= 1023 (aget (sieve 50 11 50) 50)))
(assert (= 910 (aget (sieve 36 10 0) 36)))
(doseq [invalid ["" "0" "-1" "+1" "1 2" "1.5"]]
  (assert (try (parse invalid) false (catch Exception _ true))))

(println (str "Clojure: " (solve (parse (slurp "../input.txt")) 11 50)))
