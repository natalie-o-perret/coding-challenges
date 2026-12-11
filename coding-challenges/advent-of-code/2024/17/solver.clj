(require '[clojure.string :as s])
(defn run-vm [p a b c cap]
  (loop [ip 0 a a b b c c output [] seen #{}]
    (cond (>= ip (count p)) output
          (or (seen [ip a b c]) (> (count output) cap)) nil
          :else (do (assert (< (inc ip) (count p)))
                    (let [op (p ip) v (p (inc ip)) combo (if (< v 4) v (case v 4 a 5 b 6 c 0))
                          divided (if (>= combo 63) 0 (bit-shift-right a combo))
                          seen (conj seen [ip a b c]) next (+ ip 2)]
                      (assert (not (and (#{0 2 5 6 7} op) (= v 7))) "Invalid combo")
                      (case op
                        0 (recur next divided b c output seen)
                        1 (recur next a (bit-xor b v) c output seen)
                        2 (recur next a (mod combo 8) c output seen)
                        3 (recur (if (zero? a) next v) a b c output seen)
                        4 (recur next a (bit-xor b c) c output seen)
                        5 (recur next a b c (conj output (mod combo 8)) seen)
                        6 (recur next a divided c output seen)
                        7 (recur next a b divided output seen)))))))
(defn loop-shift [p]
  (if (not= [3 0] (take-last 2 p)) 0
      (let [[valid assigned shifts outputs]
            (reduce (fn [[valid assigned shifts outputs] [op v]]
                      [(and valid (not= op 3)
                            (not (and (#{0 2 5 6 7} op) (#{5 6} v) (not (assigned v))))
                            (not (and (= op 1) (not (assigned 5))))
                            (not (and (= op 4) (not (and (assigned 5) (assigned 6))))))
                       (cond (#{1 2 4 6} op) (conj assigned 5) (= op 7) (conj assigned 6) :else assigned)
                       (if (= op 0) (conj shifts v) shifts) (+ outputs (if (= op 5) 1 0))])
                    [true #{} [] 0] (partition 2 (drop-last 2 p)))]
        (if (and valid (= 1 (count shifts)) (#{1 2 3} (first shifts)) (= outputs 1)) (first shifts) 0))))
(defn quine [p b c]
  (let [shift (loop-shift p)
        answer (if (pos? shift)
          ;; A loses shift bits and B/C have no incoming reads, so upper chunks reproduce suffixes.
                 (apply min (reduce (fn [candidates i]
                                      (let [next (vec (for [high candidates low (range (bit-shift-left 1 shift))
                                                            :when (<= high (bit-shift-right Long/MAX_VALUE shift))
                                                            :let [a (bit-or (bit-shift-left high shift) low)]
                                                            :when (= (subvec p i) (run-vm p a b c (- (count p) i)))] a))]
                                        (assert (seq next) "No quine within signed int64") next)) [0] (range (dec (count p)) -1 -1)))
          ;; shortcut: unusual loops use exhaustive search, add symbolic execution if needed for speed.
                 (loop [a 1] (if (= p (run-vm p a b c (count p))) a (recur (inc a)))))]
    (assert (= p (run-vm p answer b c (count p)))) answer))
(defn solve [text part]
  (let [[_ a b c code] (re-matches #"Register A: (\d+)\s+Register B: (\d+)\s+Register C: (\d+)\s+Program: ([0-7](?:,[0-7])*)\s*" text)]
    (assert code "Invalid VM input")
    (let [[a b c] (mapv parse-long [a b c]) p (mapv parse-long (s/split code #","))]
      (assert (and (every? some? [a b c]) (even? (count p)) (every? (fn [[op v]] (not (and (#{0 2 5 6 7} op) (= v 7)))) (partition 2 p))))
      (if (= part 2) (str (quine p b c))
          (let [output (run-vm p a b c Long/MAX_VALUE)] (assert output "Non-terminating program") (s/join "," output))))))
