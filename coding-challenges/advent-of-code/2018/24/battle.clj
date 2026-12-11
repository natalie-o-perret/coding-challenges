(ns battle (:require [clojure.string :as str]))
(defn parse [source]
  (let [team (atom nil) seen (atom #{})
        groups (reduce (fn [groups raw]
                         (let [line (str/trim raw)]
                           (cond
                             (str/blank? line) groups
                             (= line "Immune System:") (do (reset! team 0) groups)
                             (= line "Infection:") (do (reset! team 1) groups)
                             :else
                             (let [m (re-matches #"(\d+) units each with (\d+) hit points(?: \(([^)]+)\))? with an attack that does (\d+) ([a-z]+) damage at initiative (\d+)" line)
                                   _ (assert (and m (some? @team)) "Invalid group")
                                   [_ n hp traits attack kind initiative] m
                                   number (fn [s] (let [n (bigint s)] (assert (pos? n)) n))
                                   g {:team @team :units (number n) :hp (number hp) :attack (number attack) :kind kind :initiative (number initiative)}
                                   g (reduce (fn [g trait]
                                               (cond
                                                 (str/starts-with? trait "weak to ") (update g :weak into (str/split (subs trait 8) #", "))
                                                 (str/starts-with? trait "immune to ") (update g :immune into (str/split (subs trait 10) #", "))
                                                 (str/blank? trait) g
                                                 :else (throw (ex-info "Invalid trait" {}))))
                                             (assoc g :weak #{} :immune #{}) (str/split (or traits "") #"; "))]
                               (assert (not (@seen (:initiative g))) "Duplicate initiative")
                               (assert (not-any? (:immune g) (:weak g)) "Conflicting traits")
                               (swap! seen conj (:initiative g)) (conj groups g))))) [] (str/split-lines source))]
    (assert (= #{0 1} (set (map :team groups))) "Both armies required") groups))
(defn fight [groups boost]
  (loop [units (mapv :units groups)]
    (let [alive (filterv #(pos? (units %)) (range (count groups)))
          teams (set (map #(:team (groups %)) alive))
          power (fn [i] (*' (units i) (+ (:attack (groups i)) (if (zero? (:team (groups i))) boost 0))))
          damage (fn [i j] (let [kind (:kind (groups i))] (if ((:immune (groups j)) kind) 0 (*' (power i) (if ((:weak (groups j)) kind) 2 1)))))]
      (if (= 1 (count teams)) [(first teams) (reduce +' units)]
          (let [[targets _] (reduce (fn [[targets chosen] i]
                                      (let [candidates (filter #(and (not= (:team (groups i)) (:team (groups %))) (not (chosen %)) (pos? (damage i %))) alive)]
                                        (if (empty? candidates) [targets chosen]
                                            (let [j (last (sort-by #(vector (damage i %) (power %) (:initiative (groups %))) candidates))]
                                              [(assoc targets i j) (conj chosen j)]))))
                                    [{} #{}] (sort-by #(vector (- (power %)) (- (:initiative (groups %)))) alive))
                next-units (reduce (fn [current i]
                                     (let [j (targets i) a (groups i) b (groups j)
                                           d (if ((:immune b) (:kind a)) 0 (*' (current i) (+ (:attack a) (if (zero? (:team a)) boost 0)) (if ((:weak b) (:kind a)) 2 1)))
                                           loss (min (current j) (quot d (:hp b)))]
                                       (update current j - loss))) units (sort-by #(- (:initiative (groups %))) (keys targets)))]
            (if (= units next-units) [-1 (reduce +' units)] (recur next-units)))))))
(defn minimum-winning-boost [groups]
  ;; The bound fixes all possible power orderings and makes immune hits kill whole groups.
  (let [bound (inc (max (*' (apply max (map :units groups)) (apply max (map :attack groups)))
                        (apply max (map #(*' (:units %) (:hp %)) (filter #(= 1 (:team %)) groups)))))]
    (loop [boost 0]
      (when (> boost bound) (throw (ex-info "No winning boost" {})))
      (let [[winner units] (fight groups boost)] (if (zero? winner) units (recur (inc boost)))))))
(defn check []
  (let [groups (parse "Immune System:\n10 units each with 17 hit points (weak to cold) with an attack that does 5 cold damage at initiative 6\n7 units each with 30 hit points (weak to slashing) with an attack that does 13 fire damage at initiative 4\n2 units each with 52 hit points with an attack that does 11 slashing damage at initiative 2\nInfection:\n13 units each with 38 hit points with an attack that does 12 fire damage at initiative 5\n3 units each with 11 hit points with an attack that does 13 slashing damage at initiative 3\n9 units each with 37 hit points (weak to fire) with an attack that does 3 cold damage at initiative 1")]
    (assert (= 16 (second (fight groups 0))))
    (assert (= [0 5] (fight groups 11)))
    (assert (= -1 (first (fight groups 14))))
    (assert (= 5 (minimum-winning-boost groups))))
  (let [win "Immune System:\n1 units each with 10 hit points with an attack that does 10 fire damage at initiative 2\nInfection:\n1 units each with 10 hit points with an attack that does 1 cold damage at initiative 1"]
    (assert (= [0 1] (fight (parse win) 0)))
    (assert (= 1 (minimum-winning-boost (parse win))))
    (assert (= [-1 2] (fight (parse (str/replace win "10 fire" "1 fire")) 0)))))
