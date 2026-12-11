(require '[clojure.string :as str])

(defn parse [text]
  (let [pair (re-matches #"\s*([0-9]+)\s+([0-9]+)\s*" text)
        [row column]
        (if pair
          (mapv bigint (rest pair))
          (let [text (str/lower-case text)
                labels (sort (re-seq #"\b(?:row|column)\b" text))
                matches (re-seq #"\b(row|column)\s+([0-9]+)\b" text)]
            (when-not (and (= labels ["column" "row"]) (= (count matches) 2))
              (throw (ex-info "Expected one row and one column, or two integers" {})))
            (let [values (into {} (map (fn [[_ label value]] [label (bigint value)]) matches))]
              [(values "row") (values "column")])))]
    (when (or (<= row 0) (<= column 0))
      (throw (ex-info "Row and column must be positive" {})))
    [row column]))

(defn mod-power [base exponent modulus]
  (loop [base base exponent exponent result 1N]
    (if (zero? exponent)
      result
      (recur (mod (*' base base) modulus)
             (quot exponent 2)
             (if (odd? exponent) (mod (*' result base) modulus) result)))))

(defn code [row column]
  (when (or (<= row 0) (<= column 0))
    (throw (ex-info "Row and column must be positive" {})))
  (let [diagonal (- (+' row column) 2)
        index (+' (quot (*' diagonal (inc diagonal)) 2) (dec column))]
    (mod (*' 20151125 (mod-power 252533 index 33554393)) 33554393)))

(assert (= 20151125 (code 1 1)))
(assert (= 31916031 (code 2 1)))
(assert (= 18749137 (code 1 2)))
(assert (= 27995004 (code 6 6)))
(assert (= [6 6] (parse "row 6, column 6")))
(assert (= [2 1] (parse " 2\n1 ")))
(assert (= [1 2] (parse "Ignore 17: column 2, row 1.")))
(doseq [invalid ["" "0 1" "-1 2" "1 2 3" "row 1" "row -1, column 2" "row 1, column 0" "row 1, row 2, column 3" "row 1x, column 2"]]
  (assert (try (parse invalid) false (catch clojure.lang.ExceptionInfo _ true))))
(doseq [[row column] [[0 1] [1 0] [-1 2]]]
  (assert (try (code row column) false (catch clojure.lang.ExceptionInfo _ true))))

(println "Clojure:" (str (apply code (parse (slurp "../input.txt")))))
