(require '[clojure.string :as str])
(def snafu-digits {\2 2 \1 1 \0 0 \- -1 \= -2})
(defn from-snafu [s]
  (reduce (fn [n c] (assert (contains? snafu-digits c)) (+' (*' n 5) (snafu-digits c))) 0 s))
(defn to-snafu [n]
  (if (zero? n) "0"
      (loop [n n out ()]
        (if (zero? n) (apply str out)
            (let [digit (- (mod (+ n 2) 5) 2)]
              (recur (quot (- n digit) 5) (conj out ({2 \2 1 \1 0 \0 -1 \- -2 \=} digit))))))))
(defn solve [s _] (to-snafu (reduce +' (map from-snafu (str/split-lines (str/trim s))))))
