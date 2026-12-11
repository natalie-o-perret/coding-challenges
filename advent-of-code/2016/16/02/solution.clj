(require '[clojure.string :as str])
(defn solve [text size]
  (let [seed (str/trim text)
        _ (assert (and (re-matches #"[01]+" seed) (pos? size)))
        lengths (loop [xs [(count seed)]] (if (>= (peek xs) size) xs (recur (conj xs (inc (* 2 (peek xs)))))))
        block (bit-and size (- size))]
    (letfn [(parity [level n]
              (if (zero? level) (mod (count (filter #{\1} (take n seed))) 2)
                  (let [previous (lengths (dec level))]
                    (if (<= n previous) (parity (dec level) n)
                        (let [rest (- n previous 1)] (bit-xor (parity (dec level) (- previous rest)) (mod rest 2)))))))]
      (apply str (for [i (range 0 size block)] (bit-xor (parity (dec (count lengths)) i) (parity (dec (count lengths)) (+ i block)) (if (> block 1) 1 0)))))))
(assert (= "01100" (solve "10000" 20)))
(assert (= "100" (solve "1" 3)))
(println "Clojure:" (solve (slurp "../input.txt") (if (= "02" (.getName (java.io.File. (System/getProperty "user.dir")))) 35651584 272)))
