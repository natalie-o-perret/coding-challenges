(ns puzzle)
(load-file "../../intcode.clj")
(alias 'ic 'aoc2019.intcode)

(defn permutations [values]
  (if (empty? values) [[]] (for [v values tail (permutations (remove #{v} values))] (cons v tail))))
(defn signal [program phases feedback]
  (if-not feedback
    (reduce (fn [value phase] (or (last (ic/execute program [phase value])) (throw (ex-info "no output" {})))) 0 phases)
    (loop [machines (update (mapv #(ic/enqueue (ic/machine program) [%]) phases) 0 ic/enqueue [0]) last-value nil]
      (if (:halted (machines 4)) (or last-value (throw (ex-info "no feedback output" {})))
          (let [[next value progress]
                (reduce (fn [[ms last-value progress] i]
                          (if (:halted (ms i)) [ms last-value progress]
                              (let [[vm state value] (ic/run (ms i)) ms (assoc ms i vm)]
                                (case state
                                  :output [(update ms (mod (inc i) 5) ic/enqueue [value]) (if (= i 4) value last-value) true]
                                  :halted [ms last-value true]
                                  [ms last-value progress])))) [machines last-value false] (range 5))]
            (when (and (not progress) (not (:halted (next 4)))) (throw (ex-info "amplifier deadlock" {})))
            (recur next value))))))
(defn solve [text part] (let [p (ic/parse text)] (apply max (map #(signal p % (= part 2)) (permutations (if (= part 1) (range 5) (range 5 10)))))))
(defn check [] (and (= 43210 (solve "3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0" 1)) (= 139629729 (solve "3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5" 2))))
