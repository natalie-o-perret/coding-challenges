(require '[clojure.string :as str])

(defn solve [source part]

  (let [rows (mapv (fn [line] (let [v (mapv #(Long/parseLong %) (str/split (str/trim line) #"\s+"))] (assert (and (= 3 (count v)) (every? pos? v))) v)) (str/split-lines (str/trim source)))
        _ (assert (or (= part 1) (zero? (mod (count rows) 3))))
        triangles (if (= part 1) rows (mapcat #(apply map vector %) (partition 3 rows)))]
    (str (count (filter (fn [r] (let [[a b c] (sort r)] (> a (- c b)))) triangles)))))

(assert (= (solve "101 301 501\n102 302 502\n103 303 503\n201 401 601\n202 402 602\n203 403 603" 1) (nth ["3" "6"] (dec 1))))
(println (str "Clojure: " (solve (slurp "../input.txt") 1)))
