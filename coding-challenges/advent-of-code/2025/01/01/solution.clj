(require '[clojure.string :as str])

(defn password [source clicks?]
  (second
   (reduce
    (fn [[position total] line]
      (let [[_ direction digits] (re-matches #"([LR])([0-9]+)" line)]
        (when-not digits (throw (ex-info "Expected L/R and a nonnegative distance" {})))
        (let [distance (Long/parseLong digits)
              remainder (mod distance 100)
              extra (if (= direction "R") (>= (+ position remainder) 100)
                        (and (pos? position) (>= remainder position)))
              crossings (+ (quot distance 100) (if extra 1 0))
              next-position (mod (+ position (if (= direction "R") remainder (- remainder))) 100)]
          [next-position (+' total (if clicks? crossings (if (zero? next-position) 1 0)))])))
    [50 0]
    (let [text (str/replace source #"[\r\n]+$" "")]
      (if (= text "") [] (str/split-lines text))))))

(def example "L50\nL100\nR200\nL0\nR1\nL101\nR1000")
(assert (= 6 (password example false)))
(assert (= 16 (password example true)))
(assert (= 2 (password "L50\nL0\nR0\nL1\nR1" true)))
(assert (= 11 (password "R1050" true)))
(assert (= 11 (password "L1050" true)))
(assert (= 0 (password "" true)))
(println "Clojure:" (password (slurp "../input.txt") false))
