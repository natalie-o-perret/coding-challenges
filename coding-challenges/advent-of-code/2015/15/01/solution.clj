(ns solution (:require [clojure.string :as str]))

(defn parse [source]
  (mapv (fn [line]
          (let [match (re-matches #"\S+: capacity (-?\d+), durability (-?\d+), flavor (-?\d+), texture (-?\d+), calories (-?\d+)" (str/trim line))]
            (when-not match (throw (ex-info "Invalid ingredient" {})))
            (mapv parse-long (rest match))))
        (remove str/blank? (str/split-lines source))))

(defn best-score [ingredients require-calories]
  (when (or (empty? ingredients) (some #(not= 5 (count %)) ingredients))
    (throw (ex-info "Invalid ingredients" {})))
  (letfn [(search [index remaining totals]
            (let [add (fn [amount] (mapv (fn [total value] (+ total (* amount value))) totals (nth ingredients index)))]
              (if (= index (dec (count ingredients)))
                (let [combined (add remaining)]
                  (if (and require-calories (not= 500 (nth combined 4)))
                    0
                    (reduce * (map #(max 0 %) (take 4 combined)))))
                (reduce max 0 (map (fn [amount] (search (inc index) (- remaining amount) (add amount)))
                                   (range (inc remaining)))))))]
    (search 0 100 [0 0 0 0 0])))

(def sample (parse "Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8\nCinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3"))
(assert (= 62842880 (best-score sample false)))
(assert (= 57600000 (best-score sample true)))
(doseq [constrained [false true]]
  (assert (= 100000000 (best-score [[-1 -1 -1 -1 5] [1 1 1 1 5]] constrained)))
  (assert (= 100000000 (best-score (vec (repeat 3 [1 1 1 1 5])) constrained)))
  (assert (= 0 (best-score [[-1 -1 1 1 5]] constrained))))
(assert (= 0 (best-score [[1 1 1 1 4]] true)))
(assert (= 100000000 (best-score [[1 1 1 1 4]] false)))
(assert (try (best-score [] false) false (catch clojure.lang.ExceptionInfo _ true)))

(println (str "Clojure: " (best-score (parse (slurp "../input.txt")) false)))
