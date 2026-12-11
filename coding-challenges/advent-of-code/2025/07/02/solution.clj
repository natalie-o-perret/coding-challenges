(require '[clojure.string :as str])

(defn solve [source]
  (let [rows (str/split (str/replace (str/replace source "\r\n" "\n") #"\n+$" "") #"\n" -1)
        width (count (first rows))
        starts (for [y (range (count rows)) x (range (count (rows y))) :when (= \S (nth (rows y) x))] [y x])]
    (when (or (zero? width) (not= 1 (count starts))
              (some #(or (not= width (count %)) (not (re-matches #"[.^S]+" %))) rows))
      (throw (ex-info "invalid manifold" {})))
    (let [[y x] (first starts)
          [beams escaped]
          (reduce (fn [[beams escaped] row]
                    (reduce (fn [[following escaped] col]
                              (reduce (fn [[following escaped] dest]
                                        (if (<= 0 dest (dec width))
                                          [(update following dest + (beams col)) escaped]
                                          [following (+ escaped (beams col))]))
                                      [following escaped]
                                      (if (= \^ (nth row col)) [(dec col) (inc col)] [col])))
                            [(vec (repeat width 0N)) escaped] (range width)))
                  [(assoc (vec (repeat width 0N)) x 1N) 0N] (drop (inc y) rows))]
      (+ escaped (reduce + 0N beams)))))

(assert (= 6 (solve "..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n")))
(assert (= 2 (solve "S\n^\n^\n")))
(assert (= 2 (solve "S.\n^.\n")))
(println "Clojure:" (str (solve (slurp "../input.txt"))))
