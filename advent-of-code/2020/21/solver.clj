(require '[clojure.string :as str] '[clojure.set :as set])

(defn solve [source part]
  (let [foods (mapv (fn [line]
                      (let [[_ ingredients allergens] (re-matches #"([a-z]+(?: [a-z]+)*) \(contains ([a-z]+(?:, [a-z]+)*)\)" line)]
                        (when-not ingredients (throw (ex-info "Invalid food" {})))
                        (let [ingredients (str/split ingredients #" ") allergens (str/split allergens #", ")]
                          (when (or (not= (count ingredients) (count (set ingredients))) (not= (count allergens) (count (set allergens))))
                            (throw (ex-info "Duplicate food entry" {})))
                          [ingredients allergens]))) (str/split-lines source))
        _ (when (empty? foods) (throw (ex-info "No foods" {})))
        candidates (reduce (fn [candidates [ingredients allergens]]
                             (reduce (fn [candidates a] (update candidates a #(if % (set/intersection % (set ingredients)) (set ingredients)))) candidates allergens)) {} foods)]
    (letfn [(search [mapping used]
              (if (= (count mapping) (count candidates)) [mapping]
                  (let [[a options] (apply min-key (comp count second)
                                           (for [[a c] candidates :when (not (contains? mapping a))] [a (set/difference c used)]))]
                    (take 2 (mapcat #(search (assoc mapping a %) (conj used %)) options)))))]
      (let [solutions (vec (search {} #{}))]
        (when-not (= 1 (count solutions)) (throw (ex-info "Allergen bijection missing or ambiguous" {})))
        (let [mapping (first solutions) dangerous (set (vals mapping))]
          (if (= part 2) (str/join "," (map mapping (sort (keys mapping))))
              (str (count (remove dangerous (mapcat first foods))))))))))

(defn check-self []
  (let [text "mxmxvkd kfcds sqjhc nhms (contains dairy, fish)\ntrh fvjkl sbzzf mxmxvkd (contains dairy)\nsqjhc fvjkl (contains soy)\nsqjhc mxmxvkd sbzzf (contains fish)"]
    (assert (= "5" (solve text 1)))
    (assert (= "mxmxvkd,sqjhc,fvjkl" (solve text 2))))
  (assert (try (solve "a b (contains x)" 2) false (catch Exception _ true))))
