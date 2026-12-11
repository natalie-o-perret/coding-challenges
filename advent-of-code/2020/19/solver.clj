(require '[clojure.string :as str] '[clojure.set :as set])

(defn solve [source part]
  (let [sections (str/split (str/trim (str/replace source "\r\n" "\n")) #"\n\n" -1)
        _ (when-not (= 2 (count sections)) (throw (ex-info "Expected rules and messages" {})))
        number (fn [s] (when-not (re-matches #"[0-9]+" s) (throw (ex-info "Invalid rule number" {}))) (Long/parseLong s))
        pairs (mapv (fn [line]
                      (let [[key body :as pair] (str/split line #": " -1)]
                        (when-not (= 2 (count pair)) (throw (ex-info "Invalid rule" {})))
                        [(number key)
                         (if (#{"\"a\"" "\"b\""} body) (subs body 1 2)
                             (mapv (fn [branch]
                                     (when (str/blank? branch) (throw (ex-info "Empty rule" {})))
                                     (mapv number (str/split branch #"\s+")))
                                   (str/split body #" \| " -1)))]))
                    (str/split-lines (first sections)))
        rules (into (sorted-map) pairs)
        _ (when (or (not= (count pairs) (count rules)) (not (contains? rules 0))
                    (some #(not (contains? rules %)) (mapcat #(if (string? %) [] (apply concat %)) (vals rules))))
            (throw (ex-info "Duplicate or undefined rule" {})))
        rules (if (= part 2)
                (cond-> rules
                  (contains? rules 8) (assoc 8 [[42] [42 8]])
                  (contains? rules 11) (assoc 11 [[42 31] [42 11 31]])) rules)
        _ (when (some #(not (contains? rules %)) (mapcat #(if (string? %) [] (apply concat %)) (vals rules)))
            (throw (ex-info "Missing recursive dependency" {})))
        matches? (fn [message]
                   (when-not (re-matches #"[ab]+" message) (throw (ex-info "Invalid message" {})))
                   (let [n (count message)
                         initial (into {} (for [r (keys rules) start (range (inc n))] [[r start] #{}]))]
                     (loop [chart initial]
                       (let [next (reduce (fn [chart [id rule start]]
                                            (let [ends (if (string? rule)
                                                         (if (= rule (subs message start (inc start))) #{(inc start)} #{})
                                                         (reduce set/union #{}
                                                                 (map (fn [branch]
                                                                        (reduce (fn [positions child]
                                                                                  (reduce set/union #{} (map #(get chart [child %]) positions)))
                                                                                #{start} branch)) rule)))]
                                              (update chart [id start] set/union ends)))
                                          chart (for [[id rule] rules start (range n)] [id rule start]))]
                         (if (= next chart) (contains? (get chart [0 0]) n) (recur next))))))]
    (str (count (filter matches? (str/split-lines (second sections)))))))

(defn check-self []
  (assert (= "3" (solve "0: 1\n1: 1 2 | 2\n2: \"a\"\n\na\naa\naaa\nb" 1)))
  (let [text "0: 8 11\n8: 42\n11: 42 31\n42: \"a\"\n31: \"b\"\n\naab\naaab\naaaabb\nab"]
    (assert (= "1" (solve text 1)))
    (assert (= "3" (solve text 2)))))
