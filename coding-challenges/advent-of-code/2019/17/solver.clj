(load-file "../../intcode.clj")
(ns aoc2019.day17 (:require [clojure.string :as str] [aoc2019.intcode :as ic]))
(def directions [[0 -1] [1 0] [0 1] [-1 0]])
(defn add [p d] (mapv + p d))
(defn parse-map [text]
  (let [rows (str/split (str/replace text #"\n+$" "") #"\n")
        _ (assert (and (seq rows) (seq (first rows)) (apply = (map count rows))))
        cells (for [y (range (count rows)) x (range (count (first rows)))] [[x y] (nth (nth rows y) x)])
        _ (assert (every? #(str/includes? ".#^>v<" (str (second %))) cells))
        scaffold (set (for [[p tile] cells :when (not= tile \.)] p))
        robots (for [[p tile] cells :let [d (.indexOf "^>v<" (str tile))] :when (>= d 0)] [p d])]
    (assert (= 1 (count robots)) "Expected one robot") [scaffold (ffirst robots) (second (first robots))]))
(defn camera [program]
  (let [output (ic/execute program [])] (assert (every? #(<= 0 % 127) output)) (parse-map (apply str (map char output)))))
(defn alignment [s] (reduce + (for [[x y :as p] s :when (every? #(s (add p %)) directions)] (* x y))))
(defn apply-route [s p d visited tokens]
  (reduce (fn [state token]
            (when state
              (let [[p d visited] state]
                (if (#{"L" "R"} token)
                  [p (mod (+ d (if (= token "R") 1 3)) 4) visited]
                  (let [n (parse-long token)]
                    (when (and n (pos? n))
                      (loop [p p visited visited n n]
                        (if (zero? n) [p d visited]
                            (let [p (add p (directions d))]
                              (when (s p) (recur p (conj visited p) (dec n))))))))))))
          [p d visited] tokens))
(defn candidates [s p d visited tokens]
  (mapcat (fn [[turn change]]
            (let [direction (mod (+ d change) 4) delta (directions direction)]
              (loop [q p covered visited n 0 result []]
                (let [q (add q delta) n (inc n) covered (conj covered q) following (conj tokens turn (str n))]
                  (if (or (not (s q)) (> (count (str/join "," following)) 20)) result
                      (let [turnable (some #(s (add q (directions (mod (+ direction %) 4)))) [1 3])
                            result (if (or turnable (= covered s))
                                     (into (conj result [following q direction covered]) (candidates s q direction covered following)) result)]
                        (recur q covered n result))))))) [["L" 3] ["R" 1]]))
(defn generic-candidates [s p d visited tokens]
  (let [last (peek tokens)
        turns (cond-> []
                (and (not= last "R") (not= (take-last 2 tokens) ["L" "L"])) (conj ["L" p (mod (+ d 3) 4) visited])
                (not (#{"L" "R"} last)) (conj ["R" p (mod (inc d) 4) visited]))
        actions (if (or (empty? tokens) (#{"L" "R"} last))
                  (loop [q p covered visited n 0 actions turns]
                    (let [q (add q (directions d))]
                      (if (s q)
                        (let [covered (conj covered q) n (inc n)]
                          (recur q covered n (conj actions [(str n) q d covered]))) actions))) turns)]
    (reduce (fn [result [token q heading covered]]
              (let [following (conj tokens token) c [following q heading covered]]
                (cond
                  (> (count (str/join "," following)) 20) result
                  (= covered s) (reduced [c])
                  :else (let [children (generic-candidates s q heading covered following)
                              complete (some #(when (= (nth % 3) s) %) children)]
                          (if complete (reduced [complete]) (into (conj result c) children))))))
            [] actions)))
(defn validate [s start direction [main routines]]
  (assert (and (seq main) (<= (count main) 10) (= (count routines) 3) (every? #(<= 0 % 2) main)
               (every? #(and (seq %) (<= (count (str/join "," %)) 20)) routines)))
  (let [following (apply-route s start direction #{start} (mapcat #(routines %) main))]
    (assert (and following (= s (nth following 2))) "Route does not cover scaffold")))
(defn plan [s start direction]
  (letfn [(search [p d visited routines main generic]
            (cond
              (and (= visited s) (seq routines)) [main (vec (take 3 (concat routines (repeat (first routines)))))]
              (>= (count main) 10) nil
              :else
              (or (some (fn [index]
                          (when-let [[q direction covered :as following] (apply-route s p d visited (routines index))]
                            (when (not= following [p d visited]) (search q direction covered routines (conj main index) generic)))) (range (count routines)))
                  (when (< (count routines) 3)
                    (some (fn [[tokens q direction covered]]
                            (when (and (not (some #{tokens} routines)) (not= [q direction covered] [p d visited]))
                              (search q direction covered (conj routines tokens) (conj main (count routines)) generic)))
                          (sort-by (fn [[tokens _ _ covered]] [(- (count covered)) (- (count (str/join "," tokens))) (str/join "," tokens)])
                                   ((if generic generic-candidates candidates) s p d visited [])))))))]
    (let [answer (or (search start direction #{start} [] [] false) (search start direction #{start} [] [] true))]
      (assert answer "No covering route fits movement limits") (validate s start direction answer) answer)))
(defn solve [text part]
  (let [program (ic/parse text) [s start direction] (camera program)]
    (if (= part 1) (alignment s)
        (let [[main routines] (plan s start direction)
              commands (str (str/join "," (map #(nth "ABC" %) main)) "\n" (str/join "\n" (map #(str/join "," %) routines)) "\nn\n")
              output (ic/execute (assoc program 0 2) (map int commands))]
          (assert (and (seq output) (> (last output) 255)) "No dust output") (last output)))))
(defn self-test []
  (let [[s _ _] (parse-map "..#..........\n..#..........\n#######...###\n#.#...#...#.#\n#############\n..#...#...#..\n..#####...^..\n")]
    (assert (= 76 (alignment s))))
  (doseq [text ["..#\n..#\n^##\n" "##^##\n#.#.#\n#####\n" "#\n#\n^\n" ".#.\n#^#\n"]]
    (let [[s p d] (parse-map text)] (validate s p d (plan s p d))))
  (let [[s p d] (parse-map "#\n#\n^\n")]
    (validate s p d [[0] (vec (repeat 3 ["2" "L"]))])
    (assert (= p (first (apply-route s p d #{p} ["2" "L" "L" "2"]))))))
