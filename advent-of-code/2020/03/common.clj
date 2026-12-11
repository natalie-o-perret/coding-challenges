(require '[clojure.string :as str])

(defn solve [text part]
  (let [rows (vec (str/split-lines text)) width (count (first rows))]
    (assert (and (pos? width) (every? #(and (= width (count %)) (re-matches #"[.#]+" %)) rows)) "invalid tree map")
    (letfn [(trees [dx dy]
              (count (filter (fn [y] (= \# (nth (rows y) (mod (* (quot y dy) dx) width)))) (range dy (count rows) dy))))]
      (if (= part 1) (trees 3 1) (reduce *' (map (fn [[x y]] (trees x y)) [[1 1] [3 1] [5 1] [7 1] [1 2]]))))))
