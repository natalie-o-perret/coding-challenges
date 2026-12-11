(require '[clojure.string :as str])

(defn inverse [a n]
  (loop [r n s (mod a n) t 0N u 1N]
    (if (zero? s)
      (do (when (not= r 1) (throw (ex-info "Shuffle is not invertible" {}))) (mod t n))
      (let [q (quot r s)] (recur s (-' r (*' q s)) u (-' t (*' q u)))))))

(defn affine [text n]
  (when (<= n 1) (throw (ex-info "Invalid deck size" {})))
  (reduce (fn [[a b] line]
            (let [[c d] (cond
                          (= line "deal into new stack") [-1N -1N]
                          (str/starts-with? line "cut ") [1N (- (bigint (subs line 4)))]
                          (str/starts-with? line "deal with increment ") (let [c (bigint (subs line 20))] (inverse c n) [c 0N])
                          :else (throw (ex-info "Unknown shuffle" {})))]
              [(mod (*' c a) n) (mod (+' (*' c b) d) n)]))
          [1N 0N] (remove str/blank? (str/split-lines text))))

(defn shuffle-position [text n count pos backwards]
  (when (neg? count) (throw (ex-info "Negative repetitions" {})))
  (let [[a b] (affine text n)
        [c d] (loop [a a b b e count c 1N d 0N]
                (if (zero? e) [c d]
                    (recur (mod (*' a a) n) (mod (+' (*' a b) b) n) (quot e 2)
                           (if (odd? e) (mod (*' a c) n) c) (if (odd? e) (mod (+' (*' a d) b) n) d))))]
    (mod (if backwards (*' (-' pos d) (inverse c n)) (+' (*' c pos) d)) n)))

(defn answer [text part2]
  (if part2 (shuffle-position text 119315717514047N 101741582076661N 2020N true) (shuffle-position text 10007N 1N 2019N false)))

(defn checks []
  (let [sample "deal with increment 7\ndeal into new stack\ndeal into new stack"]
    (assert (= [0 3 6 9 2 5 8 1 4 7] (mapv #(shuffle-position sample 10 1 % true) (range 10))))
    (assert (= 5 (shuffle-position "cut -3" 10 7 4 false)))
    (assert (= 4 (shuffle-position "cut -3" 10 7 5 true)))
    (let [n (+ (reduce *' (repeat 80 10N)) 7) cut 123456789012345678901234567890N]
      (assert (= (mod (+' 42 (*' 11 cut)) n) (shuffle-position (str "cut " cut) n 11 42 true))))))
