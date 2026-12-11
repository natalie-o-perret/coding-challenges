(require '[clojure.string :as str])
(defn solve [s part]
  (let [[_ cycles] (reduce (fn [[x cycles] line]
                             (if (= line "noop") [x (conj cycles x)]
                                 (let [[_ n] (re-matches #"addx (-?\d+)" line)]
                                   (assert n "Invalid instruction")
                                   [(+ x (parse-long n)) (conj cycles x x)]))) [1 []] (str/split-lines (str/trim s)))]
    (if (= part 1)
      (reduce + (for [cycle [20 60 100 140 180 220] :when (<= cycle (count cycles))] (* cycle (cycles (dec cycle)))))
      (str/join "\n" (map #(apply str %) (partition-all 40 (map-indexed (fn [i x] (if (<= (abs (- (mod i 40) x)) 1) \# \.)) cycles)))))))
