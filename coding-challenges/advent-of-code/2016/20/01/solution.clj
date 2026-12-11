(require '[clojure.string :as str])
(defn solve [source maximum]
  (let [ranges (for [line (str/split-lines source) :when (not (str/blank? line))]
                 (let [[_ a b] (or (re-matches #"([0-9]+)-([0-9]+)" (str/trim line)) (throw (ex-info "Invalid range" {})))
                       a (parse-long a) b (parse-long b)]
                   (when-not (and a b (<= 0 a b maximum)) (throw (ex-info "Invalid bounds" {}))) [a b]))]
    (let [[_ count first] (reduce (fn [[cursor count first] [a b]]
                                    [(max cursor (inc b)) (+ count (max 0 (- a cursor))) (if (> a cursor) (or first cursor) first)])
                                  [0 0 nil] (sort (conj (vec ranges) [(inc maximum) (inc maximum)])))] [first count])))
(assert (= [3 2] (solve "5-8\n0-2\n4-7" 9)))
(assert (= [nil 0] (solve "0-4294967295" 4294967295)))
(let [[first _] (solve (slurp "../input.txt") 4294967295)]
  (when (nil? first) (throw (ex-info "No allowed address" {})))
  (println (str "Clojure: " first)))
