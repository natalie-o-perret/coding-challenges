(require '[clojure.string :as str])

(defn solve [text part]
  (let [code (mapv (fn [line]
                     (let [m (re-matches #"(acc|jmp|nop) ([+-][0-9]+)" line)]
                       (assert m "invalid instruction")
                       [(nth m 1) (bigint (nth m 2))])) (str/split-lines text))]
    (assert (seq code) "empty program")
    (letfn [(run [flip]
              (loop [pc 0 acc 0 seen #{}]
                (if (or (< pc 0) (>= pc (count code)) (seen pc)) [(= pc (count code)) acc pc]
                    (let [[op n] (code (int pc))
                          op (if (= pc flip) (if (= op "jmp") "nop" "jmp") op)]
                      (recur (+' pc (if (= op "jmp") n 1)) (if (= op "acc") (+' acc n) acc) (conj seen pc))))))]
      (if (= part 1)
        (let [[_ acc pc] (run -1)] (assert (<= 0 pc (count code)) "invalid program counter") acc)
        (or (some (fn [i] (when (not= "acc" (first (code i))) (let [[done acc _] (run i)] (when done acc)))) (range (count code)))
            (throw (ex-info "no repair" {})))))))
