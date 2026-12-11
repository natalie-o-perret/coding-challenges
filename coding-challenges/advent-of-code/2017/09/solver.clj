(ns solver)
(defn solve [source part]
  (loop [cs (seq (clojure.string/trim source)) depth 0 score 0 garbage 0 inside false cancel false]
    (if-let [c (first cs)]
      (cond
        cancel (recur (next cs) depth score garbage inside false)
        inside (case c
                 \! (recur (next cs) depth score garbage true true)
                 \> (recur (next cs) depth score garbage false false)
                 (recur (next cs) depth score (inc garbage) true false))
        (= c \<) (recur (next cs) depth score garbage true false)
        (= c \{) (recur (next cs) (inc depth) (+ score depth 1) garbage false false)
        (= c \}) (do (assert (pos? depth)) (recur (next cs) (dec depth) score garbage false false))
        :else (do (assert (= c \,)) (recur (next cs) depth score garbage false false)))
      (do (assert (and (zero? depth) (not inside) (not cancel))) (if (= part 1) score garbage)))))
