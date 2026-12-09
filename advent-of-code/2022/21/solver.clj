(require '[clojure.string :as str])
(defn solve [s part]
  (let [jobs (into {} (for [line (str/split-lines (str/trim s)) :let [[name job] (str/split line #": ")]]
                        [name (if (re-matches #"-?\d+" job) (bigint job) (vec (str/split job #" ")))]))
        operators {"+" + "-" - "*" * "/" /}]
    (letfn [(value [name human]
              (if (and (= name "humn") (some? human)) human
                  (let [job (jobs name)]
                    (assert job "Missing monkey")
                    (if (number? job) job
                        (let [[a op b] job] ((operators op) (value a human) (value b human)))))))
            (depends? [name]
              (or (= name "humn") (let [job (jobs name)] (and (vector? job) (or (depends? (job 0)) (depends? (job 2)))))))
            (invert [name wanted]
              (if (= name "humn") wanted
                  (let [[a op b] (jobs name) left (depends? a) right (depends? b)]
                    (assert (not= left right) "Expected one human-dependent branch")
                    (if left
                      (let [known (value b nil)] (invert a (case op "+" (- wanted known) "-" (+ wanted known) "*" (/ wanted known) "/" (* wanted known))))
                      (let [known (value a nil)] (invert b (case op "+" (- wanted known) "-" (- known wanted) "*" (/ wanted known) "/" (/ known wanted))))))))]
      (if (= part 1) (value "root" nil)
          (let [[a _ b] (jobs "root") left (depends? a) right (depends? b)
                _ (assert (not= left right))
                answer (if left (invert a (value b nil)) (invert b (value a nil)))]
            (assert (and (integer? answer) (= (value a answer) (value b answer))))
            answer)))))
