(ns aoc2023.solver
  (:require [clojure.string :as str] [clojure.set :as set] [clojure.edn :as edn]))

(defn require! [condition message]
  (when-not condition (throw (ex-info message {}))))
(defn nums [s] (mapv bigint (re-seq #"-?\d+" s)))
(defn lines [s] (str/split-lines s))
(def dirs [[1 0] [0 1] [-1 0] [0 -1]])
(defn add [[a b] [c d]] [(+ a c) (+ b d)])
(defn grid [s]
  (let [g (lines s)]
    (require! (and (seq g) (seq (first g)) (apply = (map count g))) "Ragged grid")
    g))
(defn day01 [s part]
  (let [words ["zero" "one" "two" "three" "four" "five" "six" "seven" "eight" "nine"]]
    (reduce + (for [line (lines s)]
                (let [ds (for [i (range (count line))
                               :let [c (nth line i)]
                               d (if (<= (int \0) (int c) (int \9))
                                   [(- (int c) (int \0))]
                                   (when (= part 2) (keep-indexed (fn [n word] (when (and (pos? n) (str/starts-with? (subs line i) word)) n)) words)))] d)]
                  (require! (seq ds) "No calibration digit")
                  (+ (* 10 (first ds)) (last ds)))))))
(defn day02 [s part]
  (reduce + (for [line (lines s)
                  :let [[label draws] (str/split line #":")
                        maxima (apply merge-with max (for [draw (str/split draws #";")]
                                                       (reduce (fn [m raw]
                                                                 (let [[n c] (str/split (str/trim raw) #"\s+")]
                                                                   (require! (#{"red" "green" "blue"} c) "Unknown colour")
                                                                   (update m c + (bigint n))))
                                                               {"red" 0 "green" 0 "blue" 0} (str/split draw #","))))]]
              (if (= part 1)
                (if (every? (fn [[c n]] (<= n ({"red" 12 "green" 13 "blue" 14} c))) maxima) (first (nums label)) 0)
                (reduce * (vals maxima))))))
(defn day03 [s part]
  (let [g (grid s), h (count g), w (count (first g))
        records (for [y (range h)
                      :let [matcher (re-matcher #"\d+" (g y))]
                      m (loop [out []] (if (.find matcher) (recur (conj out [(.start matcher) (.end matcher) (bigint (.group matcher))])) out))
                      :let [[lo hi n] m
                            symbols (set (for [yy (range (max 0 (dec y)) (min h (+ y 2)))
                                               x (range (max 0 (dec lo)) (min w (inc hi)))
                                               :when (not (contains? (set ".0123456789") (get-in g [yy x])))] [x yy]))]]
                  [n symbols])]
    (if (= part 1)
      (reduce + (for [[n ps] records :when (seq ps)] n))
      (reduce + (for [[[x y] ns] (reduce (fn [m [n ps]] (reduce #(update %1 %2 (fnil conj []) n) m ps)) {} records)
                      :when (and (= \* (get-in g [y x])) (= 2 (count ns)))] (reduce * ns))))))
(defn day04 [s part]
  (let [ls (lines s)]
    (loop [i 0, copies (vec (repeat (count ls) 1N)), total 0N]
      (if (= i (count ls)) (if (= part 1) total (reduce + copies))
          (let [[a b] (str/split (second (str/split (ls i) #":")) #"\|")
                n (count (set/intersection (set (nums a)) (set (nums b))))]
            (recur (inc i) (reduce #(update %1 %2 + (copies i)) copies (range (inc i) (min (count ls) (+ i n 1))))
                   (+ total (if (pos? n) (reduce *' (repeat (dec n) 2)) 0))))))))
(defn day05 [s part]
  (let [[seed & maps] (str/split s #"\n\n")
        seeds (nums seed)
        intervals (if (= part 1) (mapv #(vector % (inc %)) seeds)
                      (do (require! (even? (count seeds)) "Odd seed range list")
                          (vec (for [[a n] (partition 2 seeds) :when (pos? n)] [a (+ a n)]))))]
    (apply min (map first
                    (reduce (fn [ranges block]
                              (vec (mapcat (fn [interval]
                                             (let [[pending result]
                                                   (reduce (fn [[pending result] [dest source length]]
                                                             (reduce (fn [[rest out] [a b]]
                                                                       (let [x (max a source), y (min b (+ source length))]
                                                                         (if (< x y)
                                                                           [(cond-> rest (< a x) (conj [a x]) (< y b) (conj [y b]))
                                                                            (conj out [(+ x (- dest source)) (+ y (- dest source))])]
                                                                           [(conj rest [a b]) out])))
                                                                     [[] result] pending))
                                                           [[interval] []] (map nums (rest (lines block))))]
                                               (concat result pending))) ranges))) intervals maps)))))
(defn race [t d]
  (loop [lo 0N, hi (inc (quot t 2))]
    (if (= lo hi) (max 0 (inc (- t (* 2 lo))))
        (let [mid (quot (+ lo hi) 2)]
          (if (> (* mid (- t mid)) d) (recur lo mid) (recur (inc mid) hi))))))
(defn day06 [s part]
  (let [[ts ds] (map #(if (= part 1) (nums %) [(bigint (apply str (re-seq #"\d+" %)))]) (lines s))]
    (require! (= (count ts) (count ds)) "Mismatched races")
    (reduce * (map race ts ds))))
(defn day07 [s part]
  (let [order (if (= part 1) "23456789TJQKA" "J23456789TQKA")
        hands (for [line (lines s)
                    :let [[hand bid] (str/split line #"\s+")
                          counts (frequencies hand), jokers (if (= part 2) (get counts \J 0) 0)
                          groups (vec (sort > (vals (if (= part 2) (dissoc counts \J) counts))))
                          groups (update (if (seq groups) groups [0]) 0 + jokers)]]
                [[(vec (take 5 (concat groups (repeat 0)))) (mapv #(.indexOf order (int %)) hand)] (bigint bid)])]
    (reduce + (map-indexed (fn [i [_ bid]] (* (inc i) bid)) (sort-by first hands)))))
(defn gcd [a b] (if (zero? b) (abs a) (recur b (mod a b))))
(defn egcd [a b]
  (if (zero? b) [a 1N 0N]
      (let [[g x y] (egcd b (mod a b))] [g y (- x (* (quot a b) y))])))
(defn crt [[a m] [b n]]
  (let [g (gcd m n), q (quot n g)]
    (when (zero? (mod (- b a) g))
      (let [[_ inv _] (egcd (quot m g) q), modulus (* m q)]
        [(mod (+ a (* m (mod (* (quot (- b a) g) inv) q))) modulus) modulus]))))
(defn at-least [[a m] minimum]
  (+ a (* m (max 0 (quot (+ (- minimum a) (dec m)) m)))))
(defn combine-residues [candidates period residues]
  (set (keep identity (for [candidate candidates, r residues] (crt candidate [r period])))))
(defn day08 [s part]
  (let [[steps & ls] (lines s)
        graph (into {} (for [line ls :when (seq line) :let [[a b c] (re-seq #"[A-Za-z0-9]+" line)]] [a [b c]]))
        starts (if (= part 1) ["AAA"] (filter #(str/ends-with? % "A") (keys graph)))
        cycles (for [start starts]
                 (loop [node start, t 0, seen {}, hits #{}]
                   (let [key [node (mod t (count steps))]]
                     (if-let [mu (seen key)] [mu (- t mu) hits]
                             (recur (get-in graph [node (if (= \R (nth steps (mod t (count steps)))) 1 0)])
                                    (inc t) (assoc seen key t)
                                    (cond-> hits (if (= part 1) (= node "ZZZ") (str/ends-with? node "Z")) (conj t)))))))
        threshold (apply max (map first cycles))
        early (first (for [t (range threshold)
                           :when (every? (fn [[mu period hits]] (if (< t mu) (hits t) (some #(and (>= % mu) (zero? (mod (- t %) period))) hits))) cycles)] t))]
    (or early
        (let [candidates (reduce (fn [cs [mu period hits]] (combine-residues cs period (map #(mod % period) (filter #(>= % mu) hits)))) #{[0N 1N]} cycles)]
          (require! (seq candidates) "Destination unreachable")
          (apply min (map #(at-least % threshold) candidates))))))
(defn day09 [s part]
  (reduce + (for [line (lines s)]
              (loop [row (if (= part 1) (nums line) (vec (reverse (nums line)))), total 0N]
                (if (empty? row) total (recur (mapv - (rest row) row) (+ total (peek row))))))))
(defn day10 [s part]
  (let [g (grid s), h (count g), w (count (first g)), pipes {\| [1 3] \- [0 2] \L [0 3] \J [2 3] \7 [1 2] \F [0 1]}
        starts (for [y (range h), x (range w) :when (= \S (get-in g [y x]))] [x y])
        _ (require! (= 1 (count starts)) "Invalid start")
        start (first starts)
        connections (for [d (range 4) :let [[x y] (add start (dirs d))]
                          :when (some #{(mod (+ d 2) 4)} (pipes (get-in g [y x])))] d)
        _ (require! (= 2 (count connections)) "Invalid start pipe")
        path (loop [current start, previous nil, path [start], seen #{start}]
               (let [exits (if (= current start) connections (pipes (get-in g [(second current) (first current)])))
                     nxt (first (remove #{previous} (map #(add current (dirs %)) exits)))]
                 (if (= nxt start) path
                     (do (require! (and nxt (not (seen nxt))) "Pipe does not close")
                         (recur nxt current (conj path nxt) (conj seen nxt))))))
        area (abs (reduce + (map (fn [[[x y] [xx yy]]] (- (* x yy) (* xx y))) (partition 2 1 (conj path start)))))]
    (if (= part 1) (quot (count path) 2) (quot (+ (- area (count path)) 2) 2))))
(defn day11 [s part]
  (let [g (grid s), ey (filter #(not (str/includes? (g %) "#")) (range (count g)))
        ex (filter #(every? (fn [r] (not= \# (nth r %))) g) (range (count (first g))))
        scale (if (= part 1) 1 999999)
        ps (vec (for [y (range (count g)), x (range (count (first g))) :when (= \# (get-in g [y x]))]
                  [(+ x (* scale (count (filter #(< % x) ex)))) (+ y (* scale (count (filter #(< % y) ey))))]))]
    (reduce + (for [i (range (count ps)), j (range (inc i) (count ps))]
                (reduce + (map #(abs (- %1 %2)) (ps i) (ps j)))))))
(defn spring-count [pattern groups]
  (let [memo (atom {})]
    (letfn [(visit [i j run]
              (if (= i (count pattern))
                (if (or (and (= j (count groups)) (zero? run))
                        (and (= j (dec (count groups))) (= run (get groups j)))) 1N 0N)
                (let [key [i j run]]
                  (if-let [known (find @memo key)] (val known)
                          (let [c (nth pattern i)
                                answer (+ (if (#{\. \?} c)
                                            (cond (zero? run) (visit (inc i) j 0)
                                                  (and (< j (count groups)) (= run (groups j))) (visit (inc i) (inc j) 0)
                                                  :else 0N) 0N)
                                          (if (and (#{\# \?} c) (< j (count groups)) (< run (groups j))) (visit (inc i) j (inc run)) 0N))]
                            (swap! memo assoc key answer) answer)))))]
      (visit 0 0 0))))
(defn day12 [s part]
  (reduce + (for [line (lines s) :let [[pattern raw] (str/split line #"\s+")
                                       n (if (= part 1) 1 5)]]
              (spring-count (str/join "?" (repeat n pattern)) (vec (apply concat (repeat n (nums raw))))))))
(defn day13 [s part]
  (reduce + (for [block (str/split s #"\n\n")
                  :let [g (grid block), found (for [[data factor] [[g 100] [(apply mapv vector g) 1]]
                                                    split (range 1 (count data))
                                                    :let [wrong (reduce + (map (fn [a b] (count (filter false? (map = a b)))) (reverse (take split data)) (drop split data)))]
                                                    :when (= wrong (dec part))] (* split factor))]]
              (do (require! (= 1 (count found)) "Ambiguous reflection") (first found)))))
(defn tilt [g d]
  (let [h (count g), w (count (first g)), [dx dy] (dirs d)]
    (reduce (fn [g [x y]]
              (if (not= \O (get-in g [y x])) g
                  (let [[xx yy] (loop [xx x, yy y]
                                  (let [a (+ xx dx), b (+ yy dy)]
                                    (if (and (<= 0 a (dec w)) (<= 0 b (dec h)) (= \. (get-in g [b a]))) (recur a b) [xx yy])))]
                    (-> g (assoc-in [y x] \.) (assoc-in [yy xx] \O)))))
            g (for [y (if (pos? dy) (reverse (range h)) (range h)), x (if (pos? dx) (reverse (range w)) (range w))] [x y]))))
(defn day14 [s part]
  (let [g (mapv vec (grid s))
        final (if (= part 1) (tilt g 3)
                  (loop [g g, t 0, seen {}]
                    (if (= t 1000000000) g
                        (if-let [old (seen g)]
                          (let [period (- t old), skip (quot (- 1000000000 t) period)]
                            (if (pos? skip) (recur g (+ t (* skip period)) {})
                                (recur (reduce tilt g [3 2 1 0]) (inc t) seen)))
                          (recur (reduce tilt g [3 2 1 0]) (inc t) (assoc seen g t))))))]
    (reduce + (map-indexed (fn [y row] (* (- (count final) y) (count (filter #{\O} row)))) final))))
(defn holiday-hash [s] (reduce #(mod (* (+ %1 (int %2)) 17) 256) 0 s))
(defn day15 [s part]
  (let [instructions (str/split (str/trim s) #",")]
    (if (= part 1) (reduce + (map holiday-hash instructions))
        (let [boxes (reduce (fn [boxes raw]
                              (let [[_ label op] (re-matches #"([a-z]+)(-|=\d+)" raw)
                                    _ (require! label "Invalid lens")
                                    index (holiday-hash label), box (boxes index), at (first (keep-indexed #(when (= label (first %2)) %1) box))]
                                (assoc boxes index
                                       (if (= op "-") (vec (remove #(= label (first %)) box))
                                           (if (nil? at) (conj box [label (bigint (subs op 1))]) (assoc box at [label (bigint (subs op 1))]))))))
                            (vec (repeat 256 [])) instructions)]
          (reduce + (map-indexed (fn [i box] (reduce + (map-indexed (fn [j [_ n]] (* (inc i) (inc j) n)) box))) boxes))))))
(defn beam [g start]
  (loop [pending [start], seen #{}]
    (if (empty? pending) (count (set (map #(subvec % 0 2) seen)))
        (let [[x y d :as p] (peek pending), pending (pop pending)]
          (if (or (seen p) (not (<= 0 x (dec (count (first g))))) (not (<= 0 y (dec (count g))))) (recur pending seen)
              (let [c (get-in g [y x]), exits (cond (= c \/) [(- 3 d)] (= c \\) [(bit-xor d 1)] (and (= c \|) (even? d)) [1 3] (and (= c \-) (odd? d)) [0 2] :else [d])]
                (recur (into pending (for [nd exits :let [[xx yy] (add [x y] (dirs nd))]] [xx yy nd])) (conj seen p))))))))
(defn day16 [s part]
  (let [g (grid s), h (count g), w (count (first g))
        starts (if (= part 1) [[0 0 0]] (concat (for [x (range w), [y d] [[0 1] [(dec h) 3]]] [x y d])
                                                (for [y (range h), [x d] [[0 0] [(dec w) 2]]] [x y d])))]
    (apply max (map #(beam g %) starts))))
(defn day17 [s part]
  (let [g (grid s), h (count g), w (count (first g)), minimum (if (= part 1) 1 4), maximum (if (= part 1) 3 10)
        queue (java.util.PriorityQueue. 11 (reify java.util.Comparator (compare [_ a b] (compare (first a) (first b)))))]
    (.add queue [0N [0 0 -1 0]])
    (loop [best {[0 0 -1 0] 0N}]
      (require! (not (.isEmpty queue)) "No legal crucible path")
      (let [[cost [x y d run :as key]] (.poll queue)]
        (if (not= cost (best key)) (recur best)
            (if (and (= [x y] [(dec w) (dec h)]) (or (= d -1) (>= run minimum))) cost
                (recur (reduce (fn [best nd]
                                 (let [[xx yy] (add [x y] (dirs nd)), nr (if (= nd d) (inc run) 1), key [xx yy nd nr]]
                                   (if (and (<= 0 xx (dec w)) (<= 0 yy (dec h)) (<= nr maximum)
                                            (or (= d -1) (and (not= nd (mod (+ d 2) 4)) (or (= nd d) (>= run minimum)))))
                                     (let [nc (+ cost (- (int (get-in g [yy xx])) (int \0)))]
                                       (if (or (nil? (best key)) (< nc (best key))) (do (.add queue [nc key]) (assoc best key nc)) best)) best))) best (range 4)))))))))
(defn day18 [s part]
  (let [[x y area boundary]
        (reduce (fn [[x y area boundary] line]
                  (let [[direction raw colour] (str/split line #"\s+")
                        d (if (= part 1) (.indexOf "RDLU" direction) (Integer/parseInt (subs colour 7 8)))
                        n (if (= part 1) (bigint raw) (bigint (Long/parseLong (subs colour 2 7) 16)))
                        [dx dy] (dirs d), xx (+ x (* dx n)), yy (+ y (* dy n))]
                    [xx yy (+ area (- (* x yy) (* y xx))) (+ boundary n)])) [0N 0N 0N 0N] (lines s))]
    (require! (= [x y] [0N 0N]) "Trench not closed")
    (inc (quot (+ (abs area) boundary) 2))))
(defn day19 [s part]
  (let [[first-block second-block] (str/split s #"\n\n")
        rules (into {} (for [line (lines first-block), :let [[_ name body] (re-matches #"(\w+)\{(.+)\}" line)]]
                         [name (mapv (fn [raw] (if-let [[_ attr op n dest] (re-matches #"([xmas])([<>])(\d+):(.+)" raw)]
                                                 [(.indexOf "xmas" attr) op (bigint n) dest] [-1 "" 0 raw])) (str/split body #","))]))]
    (if (= part 1)
      (reduce + (for [line (lines second-block)
                      :let [values (into {} (for [[_ k v] (re-seq #"([xmas])=(\d+)" line)] [k (bigint v)]))
                            accepted (loop [node "in", seen #{}]
                                       (cond (= node "A") true (= node "R") false (seen node) false
                                             :else (let [[_ _ _ dest] (first (filter (fn [[i op n _]] (or (= i -1) ((if (= op "<") < >) (values (str (nth "xmas" i))) n))) (rules node)))]
                                                     (recur dest (conj seen node)))))]
                      :when accepted] (reduce + (vals values))))
      (let [active (atom #{}), memo (atom {})]
        (letfn [(count-ranges [node bounds]
                  (cond (= node "R") 0N (= node "A") (reduce * (map (fn [[lo hi]] (- hi lo)) bounds))
                        (@active [node bounds]) 0N
                        :else (if-let [known (find @memo [node bounds])] (val known)
                                      (do (swap! active conj [node bounds])
                                          (let [answer (loop [rs (rules node), remaining bounds, total 0N]
                                                         (let [[i op n dest] (first rs)]
                                                           (if (= i -1) (+ total (count-ranges dest remaining))
                                                               (let [[lo hi] (remaining i)
                                                                     yes (if (= op "<") [lo (min hi n)] [(max lo (inc n)) hi])
                                                                     no (if (= op "<") [(max lo n) hi] [lo (min hi (inc n))])
                                                                     total (+ total (if (apply < yes) (count-ranges dest (assoc remaining i yes)) 0))]
                                                                 (if (apply < no) (recur (rest rs) (assoc remaining i no) total) total)))))]
                                            (swap! active disj [node bounds]) (swap! memo assoc [node bounds] answer) answer)))))]
          (count-ranges "in" (vec (repeat 4 [1N 4001N]))))))))
(defn network [s]
  (into {} (for [line (lines s), :let [[source raw] (str/split line #" -> "), kind (first source), special (#{\% \&} kind)]]
             [(if special (subs source 1) source) [(if special kind \b) (str/split raw #", ")]])))
(defn circuit [net]
  [(into {} (for [[name [kind _]] net :when (= kind \%)] [name false]))
   (into {} (for [[name [kind _]] net :when (= kind \&)] [name (into {} (for [[source [_ ds]] net :when (some #{name} ds)] [source false]))]))])
(defn press [net state allowed gate]
  (loop [queue (conj clojure.lang.PersistentQueue/EMPTY ["button" "broadcaster" false []]), state state, counts [0N 0N], events [], rx false]
    (if (empty? queue) [state counts events rx]
        (let [[source name high path] (peek queue), queue (pop queue), counts (update counts (if high 1 0) inc), rx (or rx (and (= name "rx") (not high)))
              [kind destinations] (net name)]
          (cond (= name gate) (recur queue state counts (conj events [[(count path) path] high]) rx)
                (or (nil? kind) (and allowed (not= name "broadcaster") (not (allowed name))) (and (= kind \%) high)) (recur queue state counts events rx)
                :else (let [[state high] (cond (= kind \%) (let [v (not (get-in state [0 name]))] [(assoc-in state [0 name] v) v])
                                               (= kind \&) (let [state (assoc-in state [1 name source] high)] [state (not (every? true? (vals (get-in state [1 name]))))])
                                               :else [state high])]
                        (recur (into queue (for [[i dest] (map-indexed vector destinations) :when (or (nil? allowed) (allowed dest) (= dest gate))] [name dest high (conj path i)])) state counts events rx)))))))
(defn branch-cycles [net]
  (let [parents (for [[name [_ ds]] net :when (some #{"rx"} ds)] name)]
    (when (and (= 1 (count parents)) (= \& (first (net (first parents)))))
      (let [gate (first parents), sources (for [[name [_ ds]] net :when (some #{gate} ds)] name)
            ancestors (for [source sources]
                        (loop [pending [source], branch #{}]
                          (if (empty? pending) branch
                              (let [node (peek pending), pending (pop pending)]
                                (if (or (= node "broadcaster") (branch node)) (recur pending branch)
                                    (recur (into pending (for [[name [_ ds]] net :when (some #{node} ds)] name)) (conj branch node)))))))]
        (when (and (seq sources) (not (some #{"broadcaster"} sources))
                   (not-any? (fn [[_ [_ ds]]] (some #{"broadcaster"} ds)) net)
                   (not-any? #(contains? % gate) ancestors)
                   (= (reduce + (map count ancestors)) (count (apply set/union ancestors))))
          (mapv (fn [branch]
                  (loop [state (circuit net), last false, seen {}, rows []]
                    (if-let [mu (seen [state last])] [mu (- (count rows) mu) rows]
                            (let [[next-state _ events _] (press net state branch gate)]
                              (recur next-state (if (seq events) (second (peek events)) last) (assoc seen [state last] (count rows)) (conj rows [last events])))))) ancestors))))))
(defn day20 [s part]
  (let [net (network s)]
    (if (= part 1)
      (loop [state (circuit net), t 0, counts [0N 0N]]
        (if (= t 1000) (reduce * counts)
            (let [[state out _ _] (press net state nil nil)] (recur state (inc t) (mapv + counts out)))))
      (if-let [cycles (branch-cycles net)]
        (let [threshold (inc (apply max (map first cycles)))
              early (loop [state (circuit net), t 1]
                      (when (< t threshold) (let [[state _ _ rx] (press net state nil nil)] (if rx t (recur state (inc t))))))]
          (or early
              (let [ks (set (for [[mu _ rows] cycles, [_ events] (drop mu rows), [key high] events :when high] key))
                    answers (for [key ks
                                  :let [allowed (mapv (fn [[mu period rows]]
                                                        [period (set (for [i (range mu (+ mu period)), :let [[last events] (rows i)
                                                                                                             final (reduce (fn [v [k h]] (if (<= (compare k key) 0) h v)) last events)]
                                                                           :when final] (mod (inc i) period)))
                                                         (set (for [i (range mu (+ mu period)), [k h] (second (rows i)) :when (and (= k key) h)] (mod (inc i) period)))]) cycles)]
                                  pivot (range (count cycles))
                                  candidate (reduce (fn [cs [i [period residues triggers]]] (combine-residues cs period (if (= i pivot) (set/intersection residues triggers) residues))) #{[0N 1N]} (map-indexed vector allowed))]
                              (at-least candidate threshold))]
                (require! (seq answers) "rx never receives low") (apply min answers))))
        (loop [state (circuit net), t 1N, seen #{}]
          (require! (not (seen state)) "rx never receives low")
          (let [[next-state _ _ rx] (press net state nil nil)]
            (if rx t (recur next-state (inc t) (conj seen state)))))))))
(defn garden-walk [g start steps infinite]
  (let [n (count g), w (count (first g))
        neighbours (fn [p] (for [dir dirs, :let [[x y :as q] (add p dir)]
                                 :when (and (or infinite (and (<= 0 x (dec w)) (<= 0 y (dec n))))
                                            (not= \# (get-in g [(mod y n) (mod x w)])))] q))]
    (if (and (pos? steps) (empty? (neighbours start))) 0N
        (loop [queue (conj clojure.lang.PersistentQueue/EMPTY start), distances {start 0}, total 0N]
          (if (empty? queue) total
              (let [p (peek queue), d (distances p)
                    ns (if (< d steps) (remove #(contains? distances %) (neighbours p)) [])]
                (recur (into (pop queue) ns) (reduce #(assoc %1 %2 (inc d)) distances ns)
                       (+ total (if (= (mod d 2) (mod steps 2)) 1 0)))))))))
(defn garden [s steps infinite]
  (let [g (grid s), n (count g), w (count (first g)), starts (for [y (range n), x (range w) :when (= \S (get-in g [y x]))] [x y])
        _ (require! (= 1 (count starts)) "Invalid garden start"), start (first starts)]
    (if (or (not infinite) (<= steps 200) (not= n w)
            (every? (fn [dir] (let [[x y] (add start dir)] (= \# (get-in g [(mod y n) (mod x w)])))) dirs))
      (garden-walk g start steps infinite)
      (do (require! (= w n) "Large garden needs square tile")
          (or (first
               (keep (fn [k]
                       (let [distances (loop [queue (conj clojure.lang.PersistentQueue/EMPTY start), distances {start 0}]
                                         (if (empty? queue) distances
                                             (let [p (peek queue), neighbours (for [d dirs, :let [[x y :as q] (add p d)]
                                                                                    :when (and (<= (* (- (+ k 2)) n) x (dec (* (+ k 3) n)))
                                                                                               (<= (* (- (+ k 2)) n) y (dec (* (+ k 3) n)))
                                                                                               (not= \# (get-in g [(mod y n) (mod x n)])) (not (contains? distances q)))] q)]
                                               (recur (into (pop queue) neighbours) (reduce #(assoc %1 %2 (inc (distances p))) distances neighbours)))))
                             label (fn [[x y]] (let [xx (mod x n), yy (mod y n), tx (quot (- x xx) n), ty (quot (- y yy) n), cx (max (- k) (min k tx)), cy (max (- k) (min k ty))]
                                                 (when-let [base (distances [(+ (* cx n) xx) (+ (* cy n) yy)])] (+ base (* n (+ (abs (- tx cx)) (abs (- ty cy))))))))
                             valid (every? identity (for [ty (range (- (inc k)) (+ k 2)), tx (range (- (inc k)) (+ k 2)), y (range n), x (range n)
                                                          :when (not= \# (get-in g [y x]))
                                                          :let [p [(+ (* tx n) x) (+ (* ty n) y)], d (label p)
                                                                ns (for [dir dirs, :let [[xx yy :as q] (add p dir)] :when (not= \# (get-in g [(mod yy n) (mod xx n)]))] (label q))]]
                                                      (if (nil? d) (every? nil? ns)
                                                          (and (every? #(and (some? %) (<= (abs (- % d)) 1)) ns)
                                                               (or (and (= p start) (zero? d)) (and (pos? d) (some #{(dec d)} ns)))))))]
                         (when valid
                           (reduce + (for [ty (range (- k) (inc k)), tx (range (- k) (inc k)), y (range n), x (range n)
                                           :let [d (distances [(+ (* tx n) x) (+ (* ty n) y)]), dimensions (+ (if (= (abs tx) k) 1 0) (if (= (abs ty) k) 1 0))]
                                           :when (and (some? d) (<= d steps))]
                                       (if (zero? dimensions) (if (even? (- steps d)) 1N 0N)
                                           (let [limit (quot (- steps d) n), first-term (if (even? n) 0 (mod (- steps d) 2)), stride (if (even? n) 1 2)
                                                 count (if (or (< limit first-term) (and (even? n) (odd? (- steps d)))) 0 (inc (quot (- limit first-term) stride)))]
                                             (if (= dimensions 1) (bigint count) (+ (*' count (inc first-term)) (quot (*' stride count (dec count)) 2)))))))))) (range 1 5)))
              (garden-walk g start steps infinite))))))
(defn day21 [s part] (garden s (if (= part 1) 64 26501365) (= part 2)))
(defn day22 [s part]
  (let [bricks (sort-by #(nth % 2) (map nums (lines s)))
        parents (loop [bs bricks, i 0, top {}, parents []]
                  (if (empty? bs) parents
                      (let [[x y z xx yy zz] (first bs), cells (for [a (range x (inc xx)), b (range y (inc yy))] [a b])
                            height (apply max (map #(first (get top % [0 -1])) cells))
                            supports (set (for [cell cells :let [[h b] (get top cell [0 -1])] :when (and (= h height) (>= b 0))] b))]
                        (recur (rest bs) (inc i) (reduce #(assoc %1 %2 [(+ height (- zz z) 1) i]) top cells) (conj parents supports)))))
        children (reduce-kv (fn [m i ps] (reduce #(update %1 %2 (fnil conj #{}) i) m ps)) {} parents)]
    (if (= part 1) (count (filter (fn [i] (every? #(> (count (parents %)) 1) (children i))) (range (count parents))))
        (reduce + (for [i (range (count parents))]
                    (dec (count (loop [fallen #{i}, pending (vec (children i))]
                                  (if (empty? pending) fallen
                                      (let [b (peek pending), pending (pop pending)]
                                        (if (and (not (fallen b)) (set/subset? (parents b) fallen))
                                          (recur (conj fallen b) (into pending (children b))) (recur fallen pending))))))))))))
(defn day23 [s part]
  (let [g (grid s), start [(.indexOf (first g) ".") 0], end [(.indexOf (last g) ".") (dec (count g))]
        cells (set (for [y (range (count g)), x (range (count (first g))) :when (not= \# (get-in g [y x]))] [x y]))
        neighbours (fn [[x y :as p] slopes]
                     (let [d (.indexOf ">v<^" (int (get-in g [y x])))]
                       (filter cells (map #(add p (dirs %)) (if (and slopes (>= d 0)) [d] (range 4))))))
        nodes (conj (set (filter #(not= 2 (count (neighbours % false))) cells)) start end)
        graph (into {} (for [node nodes]
                         [node (keep (fn [nxt]
                                       (loop [previous node, current nxt, distance 1, seen #{node}]
                                         (if (nodes current) (when (not= current node) [current distance])
                                             (when-not (seen current)
                                               (let [exits (remove #{previous} (neighbours current (= part 1)))]
                                                 (when (= 1 (count exits)) (recur current (first exits) (inc distance) (conj seen current)))))))) (neighbours node (= part 1)))]))]
    (letfn [(longest [node visited]
              (if (= node end) 0
                  (reduce max -1 (for [[nxt d] (graph node) :when (not (visited nxt)), :let [tail (longest nxt (conj visited nxt))] :when (>= tail 0)] (+ d tail)))))]
      (let [answer (longest start #{start})] (require! (>= answer 0) "No hiking route") answer))))
(defn cross [[a b c] [x y z]] [(- (* b z) (* c y)) (- (* c x) (* a z)) (- (* a y) (* b x))])
(defn hail [s] (mapv #(let [v (nums %)] (require! (= 6 (count v)) "Invalid hailstone") [(subvec v 0 3) (subvec v 3)]) (lines s)))
(defn intersections [s lo hi]
  (let [stones (hail s)]
    (count (for [i (range (count stones)), j (range (inc i) (count stones))
                 :let [[[x y] [vx vy]] (stones i), [[xx yy] [wx wy]] (stones j), det (- (* vx wy) (* vy wx))]
                 :when (not (zero? det))
                 :let [t (/ (- (* (- xx x) wy) (* (- yy y) wx)) det), u (/ (- (* (- xx x) vy) (* (- yy y) vx)) det)]
                 :when (and (>= t 0) (>= u 0) (<= lo (+ x (* t vx)) hi) (<= lo (+ y (* t vy)) hi))] 1))))
(defn rock [s]
  (let [stones (hail s), [p v] (first stones)
        basis (reduce (fn [basis [q w]]
                        (let [dv (mapv - v w), dp (mapv - p q), rhs (mapv - (cross p v) (cross q w))
                              units [[1N 0N 0N] [0N 1N 0N] [0N 0N 1N]]
                              columns (concat (map #(cross % dv) units) (map #(cross dp %) units))]
                          (reduce (fn [basis component]
                                    (let [row (conj (mapv #(nth % component) columns) (rhs component))
                                          row (reduce (fn [r [pivot known]] (mapv - r (mapv #(* (r pivot) %) known))) row (sort-by key basis))
                                          pivot (first (filter #(not (zero? (row %))) (range 6)))]
                                      (if (nil? pivot) (do (require! (zero? (row 6)) "Inconsistent hailstones") basis)
                                          (assoc basis pivot (mapv #(/ % (row pivot)) row))))) basis (range 3)))) {} (rest stones))]
    (require! (= 6 (count basis)) "Rock not uniquely determined")
    (let [answer (reduce (fn [out i] (assoc out i (- ((basis i) 6) (reduce + (for [j (range (inc i) 6)] (* ((basis i) j) (out j))))))) (vec (repeat 6 0N)) (reverse (range 6)))]
      (doseq [[p v] stones]
        (let [ts (for [i (range 3) :when (not= (v i) (answer (+ i 3)))] (/ (- (answer i) (p i)) (- (v i) (answer (+ i 3)))))
              t (or (first ts) 0)]
          (require! (and (>= t 0) (every? true? (for [i (range 3)] (= (+ (answer i) (* t (answer (+ i 3)))) (+ (p i) (* t (v i))))))) "Rock misses hailstone")))
      (let [total (reduce + (take 3 answer))] (require! (integer? total) "Non-integral position sum") total))))
(defn day24 [s part] (if (= part 1) (intersections s 200000000000000N 400000000000000N) (rock s)))
(defn day25 [s part]
  (require! (= part 1) "Ceremonial part")
  (let [edges (set (for [line (lines s), :let [[a bs] (str/split line #":" 2)], b (remove str/blank? (str/split (str/trim bs) #"\s+")) :when (not= a b)] (vec (sort [a b]))))
        nodes (set (apply concat edges)), n (count nodes)
        graph (reduce (fn [g [a b]] (-> g (assoc-in [a b] 1) (assoc-in [b a] 1))) (zipmap nodes (repeat {})) edges)]
    (loop [graph graph, sizes (zipmap nodes (repeat 1)), best nil, answer 0]
      (if (= 1 (count graph)) answer
          (let [[previous selected weight]
                (loop [used #{}, weights {}, previous nil]
                  (let [selected (apply max-key #(get weights % 0) (remove used (keys graph)))]
                    (if (= (inc (count used)) (count graph)) [previous selected (get weights selected 0)]
                        (recur (conj used selected) (merge-with + weights (graph selected)) selected))))
                improved (or (nil? best) (< weight best))
                merged (merge-with + (dissoc (graph previous) selected) (dissoc (graph selected) previous))
                next-graph (into {} (for [[v adj] graph :when (not= v selected)]
                                      [v (if (= v previous) merged (cond-> (dissoc adj selected) (contains? (graph selected) v) (assoc previous (+ (get adj previous 0) (get-in graph [selected v])))))]))]
            (recur next-graph (-> sizes (update previous + (sizes selected)) (dissoc selected))
                   (if improved weight best) (if improved (* (sizes selected) (- n (sizes selected))) answer)))))))
(def solvers [nil day01 day02 day03 day04 day05 day06 day07 day08 day09 day10 day11 day12 day13 day14 day15 day16 day17 day18 day19 day20 day21 day22 day23 day24 day25])
(defn solve [day part source] ((solvers day) (str/replace (str/replace source "\r\n" "\n") #"\n+$" "") part))
(defn check-example [day part]
  (let [data (str/replace (slurp "../../examples.json") #"\"(year|day|input|answers|slow)\"\s*:" ":$1 ")
        fixtures (edn/read-string data)
        fixture (first (filter #(= day (:day %)) fixtures))]
    (assert (= (nth (:answers fixture) (dec part)) (solve day part (:input fixture))))
    (when (= day 21)
      (assert (= 202 (garden "S.#\n#..\n.#." 201 true)))
      (assert (= 0 (garden "###\n#S#\n###" 202 true))))))
