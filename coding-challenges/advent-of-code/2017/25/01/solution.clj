(require '[clojure.string :as str])
(defn field [line prefix suffix]
  (assert (and (str/starts-with? line prefix) (str/ends-with? line suffix)) "Invalid blueprint")
  (subs line (count prefix) (- (count line) (count suffix))))
(defn checksum [source]
  (let [rows (vec (remove str/blank? (map str/trim (str/split-lines source))))
        _ (assert (and (>= (count rows) 2) (zero? (mod (- (count rows) 2) 9))))
        state (field (rows 0) "Begin in state " ".")
        steps (parse-long (field (rows 1) "Perform a diagnostic checksum after " " steps."))
        _ (assert (and (some? steps) (>= steps 0)))
        rules (reduce (fn [rules offset]
                        (let [name (field (rows offset) "In state " ":")
                              _ (assert (and (not (str/blank? name)) (not (contains? rules name))))
                              branches (mapv (fn [value]
                                               (let [i (+ offset 1 (* 4 value))
                                                     _ (assert (= (rows i) (str "If the current value is " value ":")))
                                                     write (field (rows (inc i)) "- Write the value " ".")
                                                     direction (field (rows (+ i 2)) "- Move one slot to the " ".")]
                                                 (assert (and (#{"0" "1"} write) (#{"left" "right"} direction)))
                                                 [(= write "1") (if (= direction "left") -1 1) (field (rows (+ i 3)) "- Continue with state " ".")])) [0 1])]
                          (assoc rules name branches))) {} (range 2 (count rows) 9))
        _ (assert (and (contains? rules state) (every? #(contains? rules (nth % 2)) (mapcat val rules))))
        tape (java.util.HashSet.)]
    (loop [i 0 position 0 state state]
      (if (= i steps) (.size tape)
          (let [[write direction next] (get-in rules [state (if (.contains tape position) 1 0)])]
            (if write (.add tape position) (.remove tape position))
            (recur (inc i) (+ position direction) next))))))
(def test-blueprint "Begin in state A.\nPerform a diagnostic checksum after 2 steps.\nIn state A:\nIf the current value is 0:\n- Write the value 1.\n- Move one slot to the right.\n- Continue with state A.\nIf the current value is 1:\n- Write the value 0.\n- Move one slot to the left.\n- Continue with state A.")
(assert (= 2 (checksum test-blueprint)))
(println "Clojure:" (checksum (slurp "../input.txt")))
