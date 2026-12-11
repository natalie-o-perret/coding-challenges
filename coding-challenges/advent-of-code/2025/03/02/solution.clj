(require '[clojure.string :as str])

(defn max-joltage [bank width]
  (when-not (and (<= 1 width 12) (>= (count bank) width) (re-matches #"[1-9]+" bank))
    (throw (ex-info "Expected enough batteries, each rated 1 through 9" {})))
  (let [digits (mapv #(- (int %) (int \0)) bank)]
    (loop [remaining width start 0 value 0]
      (if (zero? remaining) value
          (let [best (reduce (fn [best index] (if (> (digits index) (digits best)) index best))
                             start (range (inc start) (inc (- (count digits) remaining))))]
            (recur (dec remaining) (inc best) (+ (* value 10) (digits best))))))))

(defn total-joltage [source width]
  (reduce +' 0 (map #(max-joltage % width) (str/split (str/replace source #"[\r\n]+$" "") #"\r?\n" -1))))

(assert (= 93 (max-joltage "123456789123" 2)))
(assert (= 923456789123 (max-joltage "9123456789123" 12)))
(assert (= 111111111119 (max-joltage "111111111119" 12)))
(assert (= 999999999999 (max-joltage "999999999999" 12)))
(def example "123456789123\n9123456789123\n111111111119")
(assert (= 211 (total-joltage example 2)))
(assert (= 1158024689365 (total-joltage example 12)))
(println "Clojure:" (total-joltage (slurp "../input.txt") 12))
