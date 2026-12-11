(require '[clojure.string :as str] '[clojure.set :as set])
(defn solve [source threshold]
  (let [text (str/trim source)]
    (when-not (and (str/starts-with? text "^") (str/ends-with? text "$")) (throw (ex-info "Missing anchors" {})))
    (let [[graph _ stack]
          (reduce (fn [[graph current stack] c]
                    (cond
                      (#{\N \E \S \W} c)
                      (let [[dx dy] ({\N [0 -1] \S [0 1] \E [1 0] \W [-1 0]} c)
                            pairs (map (fn [[x y :as p]] [p [(+ x dx) (+ y dy)]]) current)]
                        [(reduce (fn [g [p q]] (-> g (update p (fnil conj #{}) q) (update q (fnil conj #{}) p))) graph pairs) (set (map second pairs)) stack])
                      (= c \() [graph current (conj stack [current #{}])]
                      (and (= c \|) (seq stack)) (let [[start ends] (peek stack)] [graph start (conj (pop stack) [start (set/union ends current)])])
                      (and (= c \)) (seq stack)) [graph (set/union current (second (peek stack))) (pop stack)]
                      :else (throw (ex-info "Invalid expression" {}))))
                  [{} #{[0 0]} []] (subs text 1 (dec (count text))))]
      (when (seq stack) (throw (ex-info "Unclosed group" {})))
      (loop [queue (conj clojure.lang.PersistentQueue/EMPTY [0 0]) distances {[0 0] 0}]
        (if (empty? queue) [(apply max (vals distances)) (count (filter #(>= % threshold) (vals distances)))]
            (let [p (peek queue) unseen (remove #(contains? distances %) (graph p))]
              (recur (into (pop queue) unseen) (reduce #(assoc %1 %2 (inc (distances p))) distances unseen))))))))
(defn check []
  (assert (= [5 0] (solve "^(E|NNNN)SSSS$" 1000)))
  (assert (= [1001 2] (solve (str "^" (apply str (repeat 1001 "E")) "$") 1000)))
  (assert (= 3 (first (solve "^WNE$" 1000))))
  (assert (= 10 (first (solve "^ENWWW(NEEE|SSE(EE|N))$" 1000))))
  (assert (= [3 4] (solve "^N(E|W)N$" 2)))
  (assert (= 3 (first (solve "^N(E|)N$" 1000)))))
