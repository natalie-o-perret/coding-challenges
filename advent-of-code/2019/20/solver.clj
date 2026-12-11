(require '[clojure.string :as str])

(defn neighbours [p w length]
  (let [x (mod p w) y (quot p w)] (for [[nx ny] [[(dec x) y] [(inc x) y] [x (dec y)] [x (inc y)]] :when (and (<= 0 nx (dec w)) (<= 0 ny (dec (quot length w))))] (+ (* ny w) nx))))
(defn upper? [c] (and c (<= (int \A) (int c) (int \Z))))
(defn parse [text]
  (let [rows (str/split (str/replace text #"[\r\n]+$" "") #"\r?\n")
        _ (when (some #(some (fn [c] (not (or (#{\space \# \.} c) (upper? c)))) %) rows) (throw (ex-info "Invalid portal maze" {})))
        w (+ 2 (apply max (map count rows))) grid (vec (str (apply str (repeat w \space)) (apply str (map #(str " " % (apply str (repeat (- w 2 (count %)) \space)) " ") rows)) (apply str (repeat w \space))))
        exterior (loop [q (conj clojure.lang.PersistentQueue/EMPTY 0) seen #{0}]
                   (if (empty? q) seen (let [next (remove seen (filter #(= \space (grid %)) (neighbours (peek q) w (count grid))))] (recur (into (pop q) next) (into seen next)))))
        entries (for [p (range (count grid)) :when (= \. (grid p)) [dx dy] [[1 0] [-1 0] [0 1] [0 -1]]
                      :let [x (mod p w) y (quot p w) ax (+ x dx) ay (+ y dy) bx (+ x (* 2 dx)) by (+ y (* 2 dy))]
                      :when (and (<= 0 ax (dec w)) (<= 0 bx (dec w)) (<= 0 ay (dec (quot (count grid) w))) (<= 0 by (dec (quot (count grid) w))))
                      :let [a (+ (* ay w) ax) b (+ (* by w) bx)] :when (and (upper? (grid a)) (upper? (grid b)))
                      :let [nx (+ x (* 3 dx)) ny (+ y (* 3 dy)) label (if (pos? (+ dx dy)) (str (grid a) (grid b)) (str (grid b) (grid a)))
                            outer (or (< nx 0) (>= nx w) (< ny 0) (>= ny (quot (count grid) w)) (contains? exterior (+ (* ny w) nx)))]]
                  {:label label :p p :outer outer :letters [a b]})
        used (set (mapcat :letters entries))
        _ (when (some #(and (upper? (grid %)) (not (used %))) (range (count grid))) (throw (ex-info "Unattached portal label" {})))
        groups (group-by :label entries)
        _ (doseq [label ["AA" "ZZ"]] (when (or (not= 1 (count (groups label))) (not (:outer (first (groups label))))) (throw (ex-info "Invalid terminal portal" {}))))
        others (mapcat (fn [[label es]] (if (#{"AA" "ZZ"} label) [] (do (when (or (not= 2 (count es)) (= (:outer (first es)) (:outer (second es)))) (throw (ex-info "Portal needs inner and outer entrances" {}))) es))) groups)
        portals (vec (concat [(first (groups "AA")) (first (groups "ZZ"))] others))
        positions (mapv :p portals) mates (vec (concat [0 1] (mapcat #(vector (inc %) %) (range 2 (count portals) 2)))) inner (mapv #(not (:outer %)) portals)]
    (when (not= (count positions) (count (set positions))) (throw (ex-info "Overlapping entrances" {})))
    [grid w positions mates inner]))

(defn matrix [n] (vec (for [i (range n)] (int-array (for [j (range n)] (if (= i j) 0 -1))))))
(defn value [d i j] (aget ^ints (d i) j))
(defn improve [d i j v]
  (if (and (>= v 0) (or (< (value d i j) 0) (< v (value d i j)))) (do (aset-int ^ints (d i) j v) true) false))
(defn corridors [grid w positions positive]
  (let [n (count positions) result (matrix n) indexes (zipmap positions (range))]
    (doseq [i (range n) :when (or (not positive) (>= i 2))]
      (loop [q (conj clojure.lang.PersistentQueue/EMPTY [(positions i) 0]) seen #{(positions i)}]
        (when (seq q)
          (let [[p d] (peek q) _ (when (contains? indexes p) (aset-int ^ints (result i) (indexes p) d))
                next (if (and (pos? d) (contains? indexes p)) []
                         (for [p (neighbours p w (count grid)) :when (and (= \. (grid p)) (not (seen p)) (not (and positive (#{(positions 0) (positions 1)} p))))] p))]
            (recur (into (pop q) (map #(vector % (inc d)) next)) (into seen next)))))) result))
(defn close [d]
  (doseq [k (range (count d)) i (range (count d)) j (range (count d)) :when (and (>= (value d i k) 0) (>= (value d k j) 0))] (improve d i j (+ (value d i k) (value d k j)))))
(defn recursive [root positive mates inner]
  (doseq [i (range 2 (count mates)) j (range (count mates)) :when (and (not (inner i)) (not= i j))]
    (aset-int ^ints (root i) j -1)
    (aset-int ^ints (root j) i -1))
  (loop []
    (close positive)
    (let [changed (reduce (fn [changed [i j]] (or (improve positive i (mates j) (+ 2 (value positive (mates i) j))) changed)) false
                          (for [i (range 2 (count mates)) j (range 2 (count mates)) :when (and (inner i) (not (inner j)) (>= (value positive (mates i) j) 0))] [i j]))]
      (when changed (recur))))
  (doseq [i (range 2 (count mates)) j (range 2 (count mates)) :when (and (inner i) (not (inner j)) (>= (value positive (mates i) j) 0))]
    (improve root i (mates j) (+ 2 (value positive (mates i) j))))
  (close root) (value root 0 1))
(defn answer [text part2]
  (let [[grid w positions mates inner] (parse text) root (corridors grid w positions false)]
    (if part2 (recursive root (corridors grid w positions true) mates inner)
        (do (doseq [i (range 2 (count mates))] (improve root i (mates i) 1)) (close root) (value root 0 1)))))

(def sample "         A\n         A\n  #######.#########\n  #######.........#\n  #######.#######.#\n  #######.#######.#\n  #######.#######.#\n  #####  B    ###.#\nBC...##  C    ###.#\n  ##.##       ###.#\n  ##...DE  F  ###.#\n  #####    G  ###.#\n  #########.#####.#\nDE..#######...###.#\n  #.#########.###.#\nFG..#########.....#\n  ###########.#####\n             Z\n             Z")
(defn checks []
  (assert (= 23 (answer sample false)))
  (assert (= 26 (answer sample true)))
  (let [root (matrix 10) _ (doseq [[i j] [[0 2] [3 4] [5 7] [6 9] [8 1]]] (improve root i j 1) (improve root j i 1))
        positive (vec (for [i (range 10)] (int-array (for [j (range 10)] (if (or (= i j) (and (>= i 2) (>= j 2))) (value root i j) -1)))))]
    (assert (= 9 (recursive root positive [0 1 3 2 5 4 7 6 9 8] [false false true false true false true false true false]))))
  (let [root (matrix 4) positive (matrix 4)]
    (improve root 0 2 1)
    (improve root 2 1 1)
    (assert (= -1 (recursive root positive [0 1 3 2] [false false false true])))))
