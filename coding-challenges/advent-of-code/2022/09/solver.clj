(require '[clojure.string :as str])
(defn solve [s part]
  (let [directions {"U" [0 1] "D" [0 -1] "L" [-1 0] "R" [1 0]}
        steps (mapcat #(let [[d n] (str/split % #" ")] (assert (directions d)) (repeat (parse-long n) (directions d))) (str/split-lines (str/trim s)))
        [_ visited] (reduce (fn [[rope seen] delta]
                              (let [rope (reduce (fn [out knot]
                                                   (let [diff (mapv - (peek out) knot)]
                                                     (conj out (if (some #(> (abs %) 1) diff)
                                                                 (mapv + knot (mapv #(compare % 0) diff)) knot))))
                                                 [(mapv + (first rope) delta)] (rest rope))]
                                [rope (conj seen (peek rope))])) [(vec (repeat (if (= part 1) 2 10) [0 0])) #{[0 0]}] steps)]
    (count visited)))
