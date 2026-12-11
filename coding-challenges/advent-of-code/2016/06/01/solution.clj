(require '[clojure.string :as str])

(defn solve [source part]

  (let [rows (str/split-lines (str/trim source))]
    (assert (and (seq rows) (pos? (count (first rows))) (apply = (map count rows)) (every? #(re-matches #"[a-z]+" %) rows)))
    (apply str (map (fn [col] (->> col frequencies (sort-by (fn [[c n]] [(if (= part 1) (- n) n) c])) ffirst)) (apply map vector rows)))))

(assert (= (solve "eedadn\ndrvtee\neandsr\nraavrd\natevrs\ntsrnev\nsdttsa\nrasrtv\nnssdts\nntnada\nsvetve\ntesnvt\nvntsnd\nvrdear\ndvrsen\nenarar" 1) (nth ["easter" "advent"] (dec 1))))
(println (str "Clojure: " (solve (slurp "../input.txt") 1)))
