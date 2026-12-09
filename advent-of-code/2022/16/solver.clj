(require '[clojure.string :as str])
(defn solve [s part]
  (let [network (into {} (for [line (str/split-lines (str/trim s))
                               :let [[_ valve rate exits] (re-matches #"Valve ([A-Z]+) has flow rate=(\d+); tunnels? leads? to valves? (.*)" line)
                                     _ (assert valve)]] [valve [(parse-long rate) (str/split exits #", ")]]))
        valves (vec (sort (for [[v [rate]] network :when (pos? rate)] v)))
        n (count valves) _ (assert (< n 63))
        distances (into {} (for [source (conj valves "AA")]
                             [source (loop [queue (conj clojure.lang.PersistentQueue/EMPTY source) dist {source 0}]
                                       (if (empty? queue) dist
                                           (let [v (peek queue) unseen (remove dist (second (network v)))]
                                             (recur (into (pop queue) unseen) (reduce #(assoc %1 %2 (inc (dist v))) dist unseen)))))]))
        cache (atom {})]
    (letfn [(best [at time mask]
              (if-let [cached (get @cache [at time mask])] cached
                      (let [answer (reduce max 0
                                           (for [i (range n) :when (bit-test mask i)
                                                 :let [v (valves i) distance (get-in distances [at v]) remaining (when distance (- time distance 1))]
                                                 :when (and remaining (pos? remaining))]
                                             (+ (* remaining (first (network v))) (best v remaining (bit-clear mask i)))))]
                        (swap! cache assoc [at time mask] answer) answer)))]
      (let [mask (dec (bit-shift-left 1 n))]
        (if (= part 1) (best "AA" 30 mask)
            (reduce max 0 (for [subset (range (inc mask)) :when (<= subset (bit-xor mask subset))]
                            (+ (best "AA" 26 subset) (best "AA" 26 (bit-xor mask subset))))))))))
