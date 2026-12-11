(require '[clojure.string :as s])
(defn solve [text part]
  (let [[head body] (s/split (s/trim text) #"\r?\n\r?\n")
        towels (s/split head #", ")]
    (assert (every? seq towels))
    (reduce +' 0
            (for [design (s/split-lines body)]
              (let [dp (reduce (fn [dp i]
                                 (conj dp (reduce +' 0
                                                  (for [t towels :let [n (count t)]
                                                        :when (and (>= i n) (= t (subs design (- i n) i)))]
                                                    (nth dp (- i n)))))) [1] (range 1 (inc (count design))))
                    n (peek dp)]
                (if (= part 1) (if (pos? n) 1 0) n))))))
