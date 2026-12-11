(ns aoc2017.knot)

(defn sparse [lengths size rounds]
  (when (or (not (pos? size)) (neg? rounds)
            (some #(not (<= 0 % size)) lengths))
    (throw (ex-info "Invalid knot lengths, size or rounds" {})))
  (let [values (int-array (range size))]
    (loop [remaining (seq (apply concat (repeat rounds lengths))) position 0 skip 0]
      (if-let [length (first remaining)]
        (do
          (dotimes [i (quot length 2)]
            (let [a (mod (+ position i) size)
                  b (mod (+ position length -1 (- i)) size)
                  tmp (aget values a)]
              (aset values a (aget values b))
              (aset values b tmp)))
          (recur (next remaining) (mod (+ position length skip) size) (mod (inc skip) size)))
        (vec values)))))

(defn knot-hash [text]
  (->> (concat (map #(bit-and (int %) 255) (.getBytes ^String text "UTF-8")) [17 31 73 47 23])
       (#(sparse % 256 64))
       (partition 16)
       (mapv #(reduce bit-xor 0 %))))
