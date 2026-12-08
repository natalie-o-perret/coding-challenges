(require '[clojure.string :as str])

(def target {"children" 3 "cats" 7 "samoyeds" 2 "pomeranians" 3 "akitas" 0
             "vizslas" 0 "goldfish" 5 "trees" 3 "cars" 2 "perfumes" 1})

(defn solve [source ranged?]
  (let [matches
        (keep (fn [line]
                (let [[_ id fields] (re-matches #"Sue ([0-9]+): (.+)" line)]
                  (when-not id (throw (ex-info "Invalid Sue" {})))
                  (let [properties
                        (reduce (fn [props field]
                                  (let [[_ key value] (re-matches #"([a-z]+): ([0-9]+)" field)]
                                    (when (or (not (contains? target key)) (contains? props key))
                                      (throw (ex-info "Invalid property" {})))
                                    (assoc props key (Long/parseLong value))))
                                {} (str/split fields #", "))]
                    (when (every? (fn [[key value]]
                                    (let [expected (target key)]
                                      (cond
                                        (and ranged? (#{"cats" "trees"} key)) (> value expected)
                                        (and ranged? (#{"pomeranians" "goldfish"} key)) (< value expected)
                                        :else (= value expected))))
                                  properties)
                      (Long/parseLong id)))))
              (remove str/blank? (map str/trim (str/split-lines source))))]
    (when-not (= 1 (count matches)) (throw (ex-info "Expected exactly one matching Sue" {})))
    (first matches)))

(let [sample "Sue 1: cats: 7, trees: 3, pomeranians: 3\nSue 2: cats: 8, trees: 4, pomeranians: 2"]
  (assert (= 1 (solve sample false)))
  (assert (= 2 (solve sample true))))
(assert (= 9 (solve "Sue 9: cars: 2" false)))
(doseq [invalid ["" "Sue 1: cats: 0" "Sue 1: unknown: 0" "Sue 1: cars: 2\nSue 2: cars: 2"]]
  (assert (try (solve invalid false) false (catch Exception _ true))))

(println (str "Clojure: " (solve (slurp "../input.txt") false)))
