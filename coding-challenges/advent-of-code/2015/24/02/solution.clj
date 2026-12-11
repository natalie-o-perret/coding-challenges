(defn solve [input groups]
  (when (or (empty? input) (some #(<= % 0) input))
    (throw (ex-info "Package weights must be positive" {})))
  (let [weights (vec (sort > input))
        total (reduce +' weights)
        n (count weights)]
    (when-not (zero? (mod total groups))
      (throw (ex-info "Total weight must be divisible by the group count" {})))
    (let [target (quot total groups)
          used (boolean-array n)
          memo (atom {})]
      (letfn [(partition [left]
                (if (= left 1)
                  true
                  (let [key (vec used)]
                    (if-let [entry (find @memo key)]
                      (val entry)
                      (let [first (first (filter #(not (aget used %)) (range n)))]
                        (aset-boolean used first true)
                        (let [possible (and (<= (weights first) target)
                                            (fill (inc first) (- target (weights first)) left))]
                          (aset-boolean used first false)
                          (swap! memo assoc key possible)
                          possible))))))
              (fill [start need left]
                (cond
                  (zero? need) (partition (dec left))
                  (< (reduce +' 0 (for [i (range start n) :when (not (aget used i))] (weights i))) need) false
                  :else
                  (loop [i start previous nil]
                    (if (= i n)
                      false
                      (let [w (weights i)]
                        (if (or (aget used i) (> w need) (= w previous))
                          (recur (inc i) previous)
                          (do
                            (aset-boolean used i true)
                            (let [possible (fill (inc i) (- need w) left)]
                              (aset-boolean used i false)
                              (if possible true (recur (inc i) w))))))))))]
        (or
         (some
          (fn [size]
            (let [best (atom nil)]
              (letfn [(choose [start count need product]
                        (if (zero? count)
                          (when (and (zero? need) (partition (dec groups)))
                            (swap! best #(if % (min % product) product)))
                          (when (and (>= (- n start) count)
                                     (>= (reduce +' 0 (subvec weights start (+ start count))) need)
                                     (<= (reduce +' 0 (subvec weights (- n count))) need)
                                     (or (nil? @best) (< product @best)))
                            (loop [i start previous nil]
                              (when (<= i (- n count))
                                (let [w (weights i)]
                                  (if (or (> w need) (= w previous))
                                    (recur (inc i) previous)
                                    (do
                                      (aset-boolean used i true)
                                      (choose (inc i) (dec count) (- need w) (*' product w))
                                      (aset-boolean used i false)
                                      (recur (inc i) w)))))))))]
                (choose 0 size target 1N)
                @best)))
          (range 1 (inc n)))
         (throw (ex-info "Packages cannot be partitioned into equal-weight groups" {})))))))

(def sample [1 2 3 4 5 7 8 9 10 11])
(assert (= 99 (solve sample 3)))
(assert (= 44 (solve sample 4)))
(assert (= 90 (solve [1 2 3 4 5 9 10 12 14] 3)))
(assert (= 4 (solve [1 1 1 1 2 2 2 2] 3)))
(assert (= 2 (solve [1 1 1 1 2 2 2 2] 4)))
(assert (= 1 (solve (repeat 36 1) 3)))
(assert (= 1000000000000000000000000N (solve (repeat 6 1000000000000N) 3)))
(doseq [invalid [[] [0 1 2] [-1 2 2] [1 2 4] [1 2 3 6]]]
  (assert (try (solve invalid 3) false (catch clojure.lang.ExceptionInfo _ true))))

(println "Clojure:" (str (solve (mapv bigint (re-seq #"\S+" (slurp "../input.txt"))) 4)))
