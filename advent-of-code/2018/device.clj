(ns device
  (:require [clojure.string :as str]))

(def ops (str/split "addr addi mulr muli banr bani borr bori setr seti gtir gtri gtrr eqir eqri eqrr" #" "))
(defn ra [o] (contains? #{0 1 2 3 4 5 6 7 8 11 12 14 15} o))
(defn rb [o] (contains? #{0 2 4 6 10 12 13 15} o))
(defn require! [b] (when-not b (throw (ex-info "Invalid device input" {}))))
(defn execute [[o a b c] r]
  (let [valid? #(and (<= 0 %) (< % (count r)))]
    (when (and (<= 0 o 15) (valid? c) (or (not (ra o)) (valid? a)) (or (not (rb o)) (valid? b)))
      (let [x (if (ra o) (r a) a) y (if (rb o) (r b) b)]
        (assoc r c (cond (< o 2) (+' x y) (< o 4) (*' x y) (< o 6) (bit-and x y) (< o 8) (bit-or x y)
                         (< o 10) x (< o 13) (if (> x y) 1 0) :else (if (= x y) 1 0)))))))
(defn nums [s]
  (require! (re-matches (if (or (str/starts-with? s "Before:") (str/starts-with? s "After:"))
                          #"(?:Before|After):\s*\[\s*-?\d+\s*,\s*-?\d+\s*,\s*-?\d+\s*,\s*-?\d+\s*\]"
                          #"\s*-?\d+\s+-?\d+\s+-?\d+\s+-?\d+\s*") s))
  (mapv #(let [v (parse-long %)] (require! (some? v)) v) (re-seq #"-?\d+" s)))
(defn mapping [m]
  (letfn [(search [a used]
            (let [todo (sort-by #(count (remove used (m %))) (filter #(nil? (a %)) (range 16)))]
              (if (empty? todo) [a]
                  (loop [options (seq (remove used (m (first todo)))) answers []]
                    (if (or (nil? options) (> (count answers) 1)) answers
                        (recur (next options) (into answers (take (- 2 (count answers)) (search (assoc a (first todo) (first options)) (conj used (first options)))))))))))]
    (let [answers (vec (search (vec (repeat 16 nil)) #{}))]
      (require! (= 1 (count answers))) (first answers))))
(defn day16 [source part]
  (let [lines (vec (remove str/blank? (map str/trim (str/split-lines source))))]
    (loop [i 0 masks (vec (repeat 16 (set (range 16)))) program [] total 0]
      (if (= i (count lines))
        (if (= part 1) total
            (let [table (mapping masks)]
              (first (reduce (fn [r [o a b c]] (or (execute [(table o) a b c] r) (throw (ex-info "Invalid instruction" {})))) [0 0 0 0] program))))
        (if (str/starts-with? (lines i) "Before:")
          (do
            (require! (and (< (+ i 2) (count lines)) (not (str/includes? (lines (inc i)) ":"))))
            (require! (and (< (+ i 2) (count lines)) (str/starts-with? (lines (+ i 2)) "After:")))
            (let [before (nums (lines i)) [code a b c :as ins] (nums (lines (inc i))) after (nums (lines (+ i 2)))
                  _ (require! (and (= 4 (count before) (count ins) (count after)) (<= 0 code 15) (<= 0 c 3)))
                  matches (set (filter #(= after (execute [% a b c] before)) (range 16)))]
              (recur (+ i 3) (update masks code #(set (filter matches %))) program (+ total (if (>= (count matches) 3) 1 0)))))
          (let [_ (require! (not (str/includes? (lines i) ":"))) [code :as ins] (nums (lines i))]
            (require! (and (= 4 (count ins)) (<= 0 code 15) (<= 0 (ins 3) 3)))
            (recur (inc i) masks (conj program ins) total)))))))
(defn parse [source]
  (let [lines (mapv #(str/split (str/trim %) #"\s+") (remove str/blank? (str/split-lines source)))
        _ (require! (and (seq lines) (= 2 (count (first lines))) (= "#ip" (ffirst lines))))
        ip (parse-long (second (first lines)))
        _ (require! (<= 0 ip 5))
        p (mapv (fn [w] (require! (= 4 (count w)))
                  (let [o (.indexOf ops (first w)) v (into [o] (map parse-long (rest w)))]
                    (require! (execute v [0 0 0 0 0 0])) v)) (rest lines))]
    [ip p]))
(defn distinct-regs? [v] (and (every? #(<= 0 % 5) v) (= (count v) (count (set v)))))
(defn block? [p pc expected]
  (= expected (mapv (fn [[o a b c]] [o a (if (#{8 9} o) 0 b) c]) (subvec p pc (+ pc (count expected))))))
(defn accelerate [p pc ip r]
  (or
   (when (<= (+ pc 15) (count p))
     (let [x (get-in p [pc 3]) y (get-in p [(+ pc 1) 3]) t (get-in p [(+ pc 2) 3]) n (get-in p [(+ pc 3) 2]) a (get-in p [(+ pc 6) 3])
           expected [[9 1 0 x] [9 1 0 y] [2 x y t] [15 t n t] [0 t ip ip] [1 ip 1 ip] [0 x a a] [1 y 1 y] [12 y n t] [0 ip t ip] [9 (inc pc) 0 ip] [1 x 1 x] [12 x n t] [0 t ip ip] [9 pc 0 ip]]]
       (when (and (distinct-regs? [ip x y t n a]) (block? p pc expected) (pos? (r n)))
         (let [target (r n) sum (loop [d 1 acc (r a)]
                                  (if (> d (quot target d)) acc
                                      (recur (inc d) (if (zero? (mod target d)) (+' acc d (if (= d (quot target d)) 0 (quot target d))) acc))))]
           [(+ pc 15) (assoc r a sum x (inc target) y (inc target) t 1 ip (+ pc 14))]))))
   (when (<= (+ pc 11) (count p))
     (let [q (get-in p [pc 3]) t (get-in p [(inc pc) 3]) n (get-in p [(+ pc 3) 2]) jump (get-in p [(+ pc 10) 1])
           expected [[9 0 0 q] [1 q 1 t] [3 t 256 t] [12 t n t] [0 t ip ip] [1 ip 1 ip] [9 (+ pc 8) 0 ip] [1 q 1 q] [9 pc 0 ip] [8 q 0 n] [9 jump 0 ip]]]
       (when (and (distinct-regs? [ip q t n]) (block? p pc expected) (>= (r n) 0))
         [(inc jump) (assoc r q (quot (r n) 256) t 1 n (quot (r n) 256) ip jump)])))))
(defn day19 [source part]
  (let [[ip p] (parse source)]
    (loop [pc 0 r [(dec part) 0 0 0 0 0]]
      (if (or (< pc 0) (>= pc (count p))) (first r)
          (let [r (assoc r ip pc) [next r] (or (accelerate p pc ip r) (let [r (execute (p pc) r)] [(inc (r ip)) r]))]
            (recur next r))))))
(defn day21 [source part]
  (let [[ip p] (parse source)
        watches (filter #(let [[o a b] (p %)] (and (= o 15) (not= (= a 0) (= b 0)))) (range (count p)))
        _ (require! (and (not= ip 0) (= 1 (count watches))))
        watch (first watches) [_ a b flag] (p watch) other (if (zero? a) b a)]
    (require! (and (< (inc watch) (count p)) (not (#{0 ip} flag)) (#{[0 flag ip ip] [0 ip flag ip]} (p (inc watch)))))
    (loop [exit (+ watch 3) seen #{}]
      (when (<= 0 exit (dec (count p)))
        (let [[o a _ c] (p exit)]
          (require! (and (not (seen exit)) (= o 9) (= c ip)))
          (recur (inc a) (conj seen exit)))))
    (doseq [j (range (count p)) :let [[o a b c] (p j)]]
      (require! (and (not= c 0) (or (= j watch) (not (or (and (ra o) (= a 0)) (and (rb o) (= b 0))))))))
    (loop [pc 0 r [0 0 0 0 0 0] states #{} values #{} last-value nil]
      (if (or (< pc 0) (>= pc (count p))) (throw (ex-info "False continuation must cycle" {}))
          (let [r (assoc r ip pc)]
            (if (= pc watch)
              (cond (states r) (do (require! (some? last-value)) last-value)
                    :else (recur (inc pc) (assoc r flag 0) (conj states r) (conj values (r other)) (if (or (< (r other) 0) (values (r other)) (and (= part 1) (some? last-value))) last-value (r other))))
              (let [[next r] (or (accelerate p pc ip r) (let [r (execute (p pc) r)] [(inc (r ip)) r]))]
                (recur next r states values last-value))))))))
(defn solve [source day part] ((case day 16 day16 19 day19 21 day21) source part))
(defn self-test []
  (let [divisor "#ip 5\nseti 6 0 4\nseti 1 0 1\nseti 1 0 2\nmulr 1 2 3\neqrr 3 4 3\naddr 3 5 5\naddi 5 1 5\naddr 1 0 0\naddi 2 1 2\ngtrr 2 4 3\naddr 5 3 5\nseti 2 0 5\naddi 1 1 1\ngtrr 1 4 3\naddr 3 5 5\nseti 1 0 5\naddi 0 1000 0\nseti 99 0 5"
        division "#ip 5\nseti 1000000000000 0 1\nseti 0 0 2\naddi 2 1 3\nmuli 3 256 3\ngtrr 3 1 3\naddr 3 5 5\naddi 5 1 5\nseti 9 0 5\naddi 2 1 2\nseti 1 0 5\nsetr 2 0 1\nseti 11 0 5\neqrr 1 0 3\naddr 3 5 5\nseti 0 0 5"]
    (assert (= 1013 (day19 divisor 2)))
    (assert (= 3906250000 (day21 division 1)))
    (assert (= 0 (day21 division 2))))
  (assert (= 1 (day16 "Before: [3, 2, 1, 1]\n9 2 1 2\nAfter: [3, 2, 2, 1]" 1)))
  (assert (= (vec (range 16)) (mapping (mapv #(if (= % 1) #{0 1} #{%}) (range 16)))))
  (assert (= 8 (day19 "#ip 5\naddi 0 7 0\nseti 99 0 5" 2)))
  (let [s "#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5"]
    (assert (= 1 (day21 s 1))) (assert (= 0 (day21 s 2))))
  (let [duplicate "#ip 5\nseti 0 0 2\nseti 1 0 1\ngtri 2 1 3\naddr 1 3 1\neqrr 1 0 3\naddr 3 5 5\nseti 7 0 5\nseti 99 0 5\naddi 2 1 2\ngtri 2 2 3\naddr 3 5 5\nseti 0 0 5\nseti 0 0 2\nseti 0 0 5"]
    (assert (= 1 (day21 duplicate 1))) (assert (= 2 (day21 duplicate 2)))))
