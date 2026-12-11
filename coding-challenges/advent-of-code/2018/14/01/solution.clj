(require '[clojure.string :as str])

(defn recipes-after [count-recipes]
  (when (neg? count-recipes) (throw (ex-info "Negative recipe count" {})))
  (let [scores (byte-array (+ count-recipes 12))]
    (aset-byte scores 0 (byte 3))
    (aset-byte scores 1 (byte 7))
    (loop [n 2 a 0 b 1]
      (if (>= n (+ count-recipes 10))
        (apply str (map #(aget scores %) (range count-recipes (+ count-recipes 10))))
        (let [total (+ (aget scores a) (aget scores b))
              next-n (+ n (if (>= total 10) 2 1))]
          (when (>= total 10) (aset-byte scores n (byte 1)))
          (aset-byte scores (dec next-n) (byte (mod total 10)))
          (recur next-n (mod (+ a 1 (aget scores a)) next-n) (mod (+ b 1 (aget scores b)) next-n)))))))

(defn solve [source]
  (let [text (str/trim source)]
    (when-not (re-matches #"[0-9]+" text) (throw (ex-info "Expected digits" {})))
    (recipes-after (Integer/parseInt text))))
(assert (= "3710101245" (recipes-after 0)))
(assert (= "5158916779" (recipes-after 9)))
(assert (= "0124515891" (recipes-after 5)))
(assert (= "5941429882" (recipes-after 2018)))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
