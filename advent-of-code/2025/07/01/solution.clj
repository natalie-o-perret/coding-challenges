(require '[clojure.string :as str])

(defn solve [source]
  (let [rows (str/split (str/replace (str/replace source "\r\n" "\n") #"\n+$" "") #"\n" -1)
        width (count (first rows))
        starts (for [y (range (count rows)) x (range (count (rows y))) :when (= \S (nth (rows y) x))] [y x])]
    (when (or (zero? width) (not= 1 (count starts))
              (some #(or (not= width (count %)) (not (re-matches #"[.^S]+" %))) rows))
      (throw (ex-info "invalid manifold" {})))
    (let [[y x] (first starts)]
      (second
       (reduce (fn [[beams total] row]
                 (reduce (fn [[following total] col]
                           (if (= \^ (nth row col))
                             [(into following (filter #(<= 0 % (dec width)) [(dec col) (inc col)])) (inc total)]
                             [(conj following col) total]))
                         [#{} total] beams))
               [#{x} 0] (drop (inc y) rows))))))

(assert (= 4 (solve "..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n")))
(assert (= 1 (solve "S\n^\n^\n")))
(println "Clojure:" (solve (slurp "../input.txt")))
