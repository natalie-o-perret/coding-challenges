(ns solution
  (:require [clojure.java.io :as io]))

(defn literal-overhead [literal]
  (let [end (dec (count literal))
        hex? #(some #{%} "0123456789abcdefABCDEF")]
    (when-not (and (>= (count literal) 2) (= \" (first literal)) (= \" (last literal)))
      (throw (ex-info "Expected a quoted literal" {})))
    (loop [index 1 overhead 2]
      (if (= index end)
        overhead
        (let [c (nth literal index)]
          (cond
            (or (= c \") (< (int c) 32)) (throw (ex-info "Unescaped quote or control character" {}))
            (not= c \\) (recur (inc index) overhead)
            (and (< (inc index) end) (#{\\ \"} (nth literal (inc index))))
            (recur (+ index 2) (inc overhead))
            (and (< (+ index 3) end) (= \x (nth literal (inc index)))
                 (hex? (nth literal (+ index 2))) (hex? (nth literal (+ index 3))))
            (recur (+ index 4) (+ overhead 3))
            :else (throw (ex-info "Invalid escape" {}))))))))

(assert (= 12 (reduce + (map literal-overhead ["\"\"" "\"abc\"" "\"aaa\\\"aaa\"" "\"\\x27\""]))))
(assert (= 3 (literal-overhead "\"\\\\\"")))
(assert (= 2 (literal-overhead "\"é🙂\"")))
(doseq [invalid ["" "\"" "abc" "\"\\q\"" "\"\\x0\"" "\"\\xgg\"" "\"a\"b\"" "\"\\\"" "\"\t\""]]
  (assert (try (literal-overhead invalid) false (catch clojure.lang.ExceptionInfo _ true))))

(with-open [reader (io/reader "../input.txt")]
  (println (str "Clojure: " (reduce + (map literal-overhead (line-seq reader))))))
