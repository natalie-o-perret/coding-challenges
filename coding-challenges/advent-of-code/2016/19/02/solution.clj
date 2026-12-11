(require '[clojure.string :as str])
(defn solve [n]
  (when-not (pos? n) (throw (ex-info "Expected positive elf count" {})))
  (let [p (loop [p 1N] (if (<= (* 2 p) n) (recur (* 2 p)) p))
        q (loop [q 1N] (if (<= (* 3 q) n) (recur (* 3 q)) q))]
    [(inc (* 2 (- n p))) (cond (= n q) n (<= n (* 2 q)) (- n q) :else (- (* 2 n) (* 3 q)))]))
(assert (= [3 2] (solve 5)))
(assert (= [1 1] (solve 1)))
(let [s (str/trim (slurp "../input.txt"))]
  (when-not (re-matches #"[0-9]+" s) (throw (ex-info "Invalid count" {})))
  (println (str "Clojure: " (second (solve (bigint s))))))
