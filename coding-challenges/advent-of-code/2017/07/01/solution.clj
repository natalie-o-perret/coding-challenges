(require '[clojure.string :as str])
(defn words [s] (re-seq #"\S+" s))
(defn solve [source part]
  (let [entries (for [line (str/split-lines source) :let [[_ name weight children] (re-matches #"([a-z]+) \((\d+)\)(?: -> ([a-z]+(?:, [a-z]+)*))?" line)]]
                  (do (assert name) [name [(parse-long weight) (if children (str/split children #", ") [])]]))
        nodes (into {} entries) edges (for [[name [_ children]] nodes child children] [child name]) parents (into {} edges)
        roots (remove #(contains? parents %) (keys nodes)) totals (atom {})]
    (assert (= (count entries) (count nodes))) (assert (= (count edges) (count parents)))
    (assert (every? #(contains? nodes %) (keys parents))) (assert (= 1 (count roots)))
    (let [root (first roots)]
      (letfn [(total [name visiting] (assert (not (contains? visiting name)))
                (let [[weight children] (nodes name) sum (+ weight (reduce + (map #(total % (conj visiting name)) children)))] (swap! totals assoc name sum) sum))
              (balanced [name changed delta]
                (let [[weight children] (nodes name) sub (mapv #(balanced % changed delta) children)]
                  (when (and (every? some? sub) (<= (count (set sub)) 1)) (+ weight (if (= name changed) delta 0) (reduce + sub)))))]
        (total root #{}) (assert (= (count nodes) (count @totals)))
        (if (= part 1) root
            (let [answers (keep (fn [[name [weight _]]]
                                  (loop [branch name]
                                    (when-let [parent (parents branch)]
                                      (if-let [sibling (first (remove #{branch} (second (nodes parent))))]
                                        (let [delta (- (@totals sibling) (@totals branch))]
                                          (when (and (not (zero? delta)) (some? (balanced root name delta))) (+ weight delta)))
                                        (recur parent))))) nodes)]
              (assert (= 1 (count answers))) (str (first answers))))))))
(assert (= "root" (solve "root (1) -> left, right\nleft (1) -> a, b, c\na (2)\nb (2)\nc (3)\nright (7)" 1)))
(assert (= "tknk" (solve "pbga (66)\nxhth (57)\nebii (61)\nhavc (66)\nktlj (57)\nfwft (72) -> ktlj, cntj, xhth\nqoyq (66)\npadx (45) -> pbga, havc, qoyq\ntknk (41) -> ugml, padx, fwft\njptl (61)\nugml (68) -> gyxo, ebii, jptl\ngyxo (61)\ncntj (57)" 1)))
(println "Clojure:" (solve (slurp "../input.txt") 1))
