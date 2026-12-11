(require '[clojure.string :as str])
(defn parse-monkeys [s]
  (mapv (fn [block]
          (let [lines (str/split-lines block)
                [_ operator operand] (re-find #"new = old ([+*]) (old|\d+)" block)
                numbers (mapv #(parse-long (re-find #"\d+" %)) (drop 3 lines))]
            (assert operator)
            {:items (into clojure.lang.PersistentQueue/EMPTY (map bigint (re-seq #"\d+" (second lines))))
             :operator operator :operand (when (not= operand "old") (bigint operand))
             :divisor (numbers 0) :yes (numbers 1) :no (numbers 2) :count 0}))
        (str/split (str/trim s) #"\n\s*\n")))
(defn monkey-business [s rounds relief]
  (let [initial (parse-monkeys s)
        modulus (reduce *' (map :divisor initial))
        result (nth (iterate (fn [monkeys]
                               (reduce (fn [monkeys index]
                                         (loop [monkeys monkeys]
                                           (let [{:keys [items operator operand divisor yes no]} (monkeys index)]
                                             (if (empty? items) monkeys
                                                 (let [old (peek items)
                                                       value ((if (= operator "+") +' *') old (or operand old))
                                                       value (if relief (quot value 3) (mod value modulus))
                                                       target (if (zero? (mod value divisor)) yes no)]
                                                   (assert (< -1 target (count monkeys)))
                                                   (recur (-> monkeys (update-in [index :items] pop)
                                                              (update-in [index :count] inc)
                                                              (update-in [target :items] conj value)))))))) monkeys (range (count monkeys)))) initial) rounds)]
    (reduce *' (take 2 (sort > (map :count result))))))
(defn solve [s part] (monkey-business s (if (= part 1) 20 10000) (= part 1)))
