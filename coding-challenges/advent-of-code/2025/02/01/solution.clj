(require '[clojure.string :as str])

(defn mobius [number]
  (loop [n number prime 2 sign 1]
    (cond
      (> (* prime prime) n) (if (> n 1) (- sign) sign)
      (not (zero? (mod n prime))) (recur n (inc prime) sign)
      (zero? (mod (quot n prime) prime)) 0
      :else (recur (quot n prime) (inc prime) (- sign)))))

(defn invalid-sum [source any-repeats?]
  ;; shortcut: IDs have at most 18 digits, widen the bound and fixed-width peers for larger IDs.
  (let [ranges (sort
                (for [raw (str/split (str/trim source) #"," -1)]
                  (let [item (str/trim raw)]
                    (when-not (re-matches #"[1-9][0-9]{0,17}-[1-9][0-9]{0,17}" item)
                      (throw (ex-info "Expected positive ranges of at most 18 digits, without leading zeroes" {})))
                    (let [[low high :as ends] (mapv bigint (str/split item #"-"))]
                      (when (> low high) (throw (ex-info "Reversed range" {})))
                      ends))))
        merged (reduce (fn [acc [low high]]
                         (if (and (seq acc) (<= low (inc (second (peek acc)))))
                           (conj (pop acc) [(first (peek acc)) (max high (second (peek acc)))])
                           (conj acc [low high]))) [] ranges)
        powers (vec (take 19 (iterate #(*' 10 %) 1N)))]
    (reduce +'
            0N
            (for [[low high] merged
                  length (range 2 19)
                  width (range 1 (inc (quot length 2)))
                  :when (and (zero? (mod length width)) (or any-repeats? (= length (* 2 width))))
                  ;; Mobius coefficients deduplicate IDs with several repeating periods.
                  :let [coefficient (if any-repeats? (- (mobius (quot length width))) 1)
                        factor (quot (dec (powers length)) (dec (powers width)))
                        first-block (max (powers (dec width)) (quot (+ low factor -1) factor))
                        last-block (min (dec (powers width)) (quot high factor))]
                  :when (<= first-block last-block)]
              (quot (*' coefficient factor (+ first-block last-block) (inc (- last-block first-block))) 2)))))

(assert (= 495 (invalid-sum "1-120" false)))
(assert (= 606 (invalid-sum "1-120" true)))
(assert (= 66 (invalid-sum "11-22,22-33" true)))
(assert (= 0 (invalid-sum "121212-121212" false)))
(assert (= 121212 (invalid-sum "121212-121212" true)))
(assert (= 111111 (invalid-sum "111111-111111" true)))
(assert (= 0 (invalid-sum "10000-10005" true)))
(assert (= 999999999999999999 (invalid-sum "999999999999999999-999999999999999999" true)))
(println "Clojure:" (str (invalid-sum (slurp "../input.txt") false)))
