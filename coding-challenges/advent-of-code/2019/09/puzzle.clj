(ns puzzle)
(load-file "../../intcode.clj")
(alias 'ic 'aoc2019.intcode)

(defn solve [text part] (or (last (ic/execute (ic/parse text) [part])) (throw (ex-info "no BOOST output" {}))))
(defn check [] (let [q [109 1 204 -1 1001 100 1 100 1008 100 16 101 1006 101 0 99]] (and (= q (ic/execute q [])) (= [1219070632396864] (ic/execute [1102 34915192 34915192 7 4 7 99 0] [])) (= 2 (solve "109,1,203,2,204,2,99" 2)))))
