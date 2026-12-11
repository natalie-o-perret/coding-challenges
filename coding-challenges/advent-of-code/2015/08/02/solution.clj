(ns solution
  (:require [clojure.java.io :as io]))

(defn encoding-overhead [literal]
  (+ 2 (count (filter #{\" \\} literal))))

(assert (= 19 (reduce + (map encoding-overhead ["\"\"" "\"abc\"" "\"aaa\\\"aaa\"" "\"\\x27\""]))))
(assert (= 6 (encoding-overhead "\"\\\\\"")))
(assert (= 4 (encoding-overhead "\"é🙂\"")))
(assert (= 2 (encoding-overhead "")))

(with-open [reader (io/reader "../input.txt")]
  (println (str "Clojure: " (reduce + (map encoding-overhead (line-seq reader))))))
