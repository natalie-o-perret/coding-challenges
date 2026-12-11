(require '[clojure.string :as str])

(defn solve [text part]
  (let [ns (mapv (fn [s]
                   (assert (re-matches #"[0-9]+" s) "invalid expense")
                   (bigint s)) (str/split-lines text))]
    (letfn [(choose [start needed remaining product]
              (if (zero? needed)
                (when (zero? remaining) product)
                (some (fn [i] (choose (inc i) (dec needed) (- remaining (ns i)) (*' product (ns i))))
                      (range start (count ns)))))]
      (or (choose 0 (inc part) 2020 1) (throw (ex-info "no expense combination" {}))))))
