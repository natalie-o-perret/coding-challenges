(require '[clojure.string :as str])
(defn solve [s part]
  (let [[drawing commands] (str/split s #"\n\s*\n" 2)
        rows (str/split-lines drawing)
        n (count (re-seq #"\d+" (last rows)))
        stacks (mapv (fn [i] (vec (keep #(let [c (get % (+ 1 (* 4 i)) \space)] (when (Character/isLetter c) c)) (reverse (butlast rows))))) (range n))
        result (reduce (fn [stacks line]
                         (let [[n from to] (map parse-long (re-seq #"\d+" line))
                               from (dec from) to (dec to)
                               source (stacks from)
                               _ (assert (<= n (count source)))
                               moved (subvec source (- (count source) n))]
                           (if (= from to) stacks
                               (-> stacks
                                   (assoc from (subvec source 0 (- (count source) n)))
                                   (update to into (if (= part 1) (reverse moved) moved)))))) stacks (str/split-lines (str/trim commands)))]
    (apply str (map peek result))))
