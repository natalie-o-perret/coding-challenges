(require '[clojure.string :as str])
(defn words [s] (re-seq #"\S+" s))
(defn solve [source part]
  (let [[registers highest]
        (reduce (fn [[registers highest] line]
                  (let [[name operation amount keyword condition comparison value :as f] (words line)
                        _ (assert (and (= 7 (count f)) (= keyword "if") (#{"inc" "dec"} operation)))
                        registers (merge (hash-map name 0 condition 0) registers) a (registers condition) b (parse-long value)
                        yes ((case comparison ">" > "<" < ">=" >= "<=" <= "==" = "!=" not=) a b)
                        next-value (+ (registers name) (if yes (* (parse-long amount) (if (= operation "inc") 1 -1)) 0))]
                    [(assoc registers name next-value) (max highest next-value)])) [{} 0] (str/split-lines source))]
    (str (if (= part 1) (if (seq registers) (apply max (vals registers)) 0) highest))))
(assert (= "0" (solve "a dec 1 if b == 0" 1)))
(assert (= "-5" (solve "a inc 5 if a == 0\na dec 10 if a == 5" 1)))
(assert (= "1" (solve "b inc 5 if a > 1\na inc 1 if b < 5\nc dec -10 if a >= 1\nc inc -20 if c == 10" 1)))
(println "Clojure:" (solve (slurp "../input.txt") 1))
