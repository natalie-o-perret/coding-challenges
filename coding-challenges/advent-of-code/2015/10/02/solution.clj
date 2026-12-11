(ns solution
  (:require [clojure.string :as str]))

(defn valid-input? [text]
  (boolean (re-matches #"[0-9]+" text)))

(defn look-and-say [^String text]
  (let [output (StringBuilder.)
        length (.length text)]
    (loop [start 0]
      (if (= start length)
        (.toString output)
        (let [end (loop [end (inc start)]
                    (if (and (< end length)
                             (= (.charAt text start) (.charAt text end)))
                      (recur (inc end))
                      end))]
          (.append output (long (- end start)))
          (.append output (.charAt text start))
          (recur end))))))

(doseq [[source expected] [["1" "11"]
                           ["11" "21"]
                           ["21" "1211"]
                           ["1211" "111221"]
                           ["111221" "312211"]
                           ["" ""]
                           ["111111111111" "121"]]]
  (assert (= expected (look-and-say source))))
(assert (valid-input? "0123456789"))
(assert (not (valid-input? "")))
(assert (not (valid-input? "12x")))
(assert (not (valid-input? "\u0661")))

(let [input (str/trim (slurp "../input.txt"))]
  (when-not (valid-input? input)
    (throw (ex-info "Input must be non-empty ASCII decimal digits" {})))
  (loop [sequence input
         remaining 50]
    (if (zero? remaining)
      (println (str "Clojure: " (count sequence)))
      (recur (look-and-say sequence) (dec remaining)))))
