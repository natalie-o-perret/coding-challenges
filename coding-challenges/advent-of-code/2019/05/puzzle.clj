(ns puzzle)
(load-file "../../intcode.clj")
(alias 'ic 'aoc2019.intcode)

(defn solve [text part]
  (let [outputs (ic/execute (ic/parse text) [(if (= part 1) 1 5)])]
    (when (or (empty? outputs) (and (= part 1) (some #(not (zero? %)) (butlast outputs)))) (throw (ex-info "failed diagnostic" {})))
    (last outputs)))
(defn check [] (and (= 1 (solve "3,0,4,0,99" 1)) (= 5 (solve "3,0,4,0,99" 2)) (= [1] (ic/execute [3 9 8 9 10 9 4 9 99 -1 8] [8]))))
