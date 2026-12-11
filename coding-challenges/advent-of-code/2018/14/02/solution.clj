(require '[clojure.string :as str])

(defn matches? [^bytes scores ^bytes target start n]
  (and (>= start 0) (<= (+ start (alength target)) n)
       (loop [i (dec (alength target))]
         (or (neg? i)
             (and (= (aget scores (+ start i)) (aget target i)) (recur (dec i)))))))

(defn recipes-before [text]
  (when-not (re-matches #"[0-9]+" text) (throw (ex-info "Expected digits" {})))
  (let [target (byte-array (map #(- (int %) (int \0)) text))
        initial (byte-array 32)]
    (aset-byte initial 0 (byte 3))
    (aset-byte initial 1 (byte 7))
    (cond
      (matches? initial target 0 2) 0
      (matches? initial target 1 2) 1
      :else
      (loop [^bytes scores initial n 2 a 0 b 1]
        (let [^bytes scores (if (> (+ n 2) (alength scores))
                              (java.util.Arrays/copyOf scores (Math/multiplyExact (alength scores) (int 2))) scores)
              total (+ (aget scores a) (aget scores b))
              two (>= total 10)
              next-n (+ n (if two 2 1))]
          (when two (aset-byte scores n (byte 1)))
          (aset-byte scores (dec next-n) (byte (mod total 10)))
          (cond
            (and two (matches? scores target (- (inc n) (alength target)) (inc n))) (- (inc n) (alength target))
            (matches? scores target (- next-n (alength target)) next-n) (- next-n (alength target))
            :else (recur scores next-n (mod (+ a 1 (aget scores a)) next-n) (mod (+ b 1 (aget scores b)) next-n))))))))

(defn solve [source] (recipes-before (str/trim source)))
(doseq [[text expected] [["3" 0] ["7" 1] ["37" 0] ["1" 2] ["10" 2] ["51589" 9] ["01245" 5] ["59414" 2018]]]
  (assert (= expected (solve text))))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
