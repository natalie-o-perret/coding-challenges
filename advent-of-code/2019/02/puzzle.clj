(ns puzzle)
(load-file "../../intcode.clj")
(alias 'ic 'aoc2019.intcode)

(defn alarm [program noun verb]
  (loop [vm (-> (ic/machine program) (assoc-in [:memory 1] noun) (assoc-in [:memory 2] verb))]
    (let [[next state _] (ic/run vm)]
      (case state
        :halted (get (:memory next) 0 0)
        :blocked (throw (ex-info "unexpected input" {}))
        (recur next)))))

(defn search [program target]
  (or (first (for [noun (range 100) verb (range 100) :when (= target (alarm program noun verb))] (+ (* 100 noun) verb)))
      (throw (ex-info "no noun and verb" {}))))

(defn solve [text part] (let [p (ic/parse text)] (if (= part 1) (alarm p 12 2) (search p 19690720))))
(defn check [] (and (= 2 (alarm [1 0 0 0 99] 0 0)) (= 0 (search [1 0 0 0 99] 2))))
