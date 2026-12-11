(require '[clojure.string :as str])

(defn evaluate [text advanced?]
  (let [tokens (vec (re-seq #"[0-9]+|[+*()]" text))
        at (atom 0)]
    (when-not (= (str/replace text #"\s" "") (apply str tokens))
      (throw (ex-info "Invalid arithmetic token" {})))
    (letfn [(expression [minimum]
              (let [token (get tokens @at)]
                (swap! at inc)
                (let [initial (cond
                                (= token "(") (let [value (expression 0)]
                                                (when-not (= ")" (get tokens @at)) (throw (ex-info "Missing parenthesis" {})))
                                                (swap! at inc)
                                                value)
                                (and token (re-matches #"[0-9]+" token)) (bigint token)
                                :else (throw (ex-info "Expected operand" {})))]
                  (loop [value initial]
                    (let [op (get tokens @at)
                          precedence (if (and advanced? (= op "+")) 2 1)]
                      (if (and (#{"+" "*"} op) (>= precedence minimum))
                        (do (swap! at inc)
                            (let [right (expression (inc precedence))]
                              (recur (if (= op "+") (+' value right) (*' value right)))))
                        value))))))]
      (let [value (expression 0)]
        (when-not (= @at (count tokens)) (throw (ex-info "Trailing tokens" {})))
        value))))

(defn solve [source part]
  (let [lines (str/split-lines source)]
    (when (or (empty? lines) (some str/blank? lines)) (throw (ex-info "Expected expressions" {})))
    (str (reduce +' (map #(evaluate % (= part 2)) lines)))))

(defn check-self []
  (assert (= "71" (solve "1 + 2 * 3 + 4 * 5 + 6" 1)))
  (assert (= "231" (solve "1 + 2 * 3 + 4 * 5 + 6" 2)))
  (assert (= "84" (solve "12 * (3 + 4)" 2))))
