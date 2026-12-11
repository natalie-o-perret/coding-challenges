(require '[clojure.string :as str])
(defn rotate [s n]
  (let [n (mod n (count s)) cut (- (count s) n)] (str (subs s cut) (subs s 0 cut))))
(defn apply-op [s line inverse]
  (let [idx (fn [x] (let [i (parse-long x)] (when-not (and i (<= 0 i) (< i (count s))) (throw (ex-info "Index out of bounds" {}))) i))
        letter (fn [x] (when-not (and (= 1 (count x)) (str/includes? s x)) (throw (ex-info "Unknown letter" {}))) (first x))]
    (cond
      (re-matches #"swap position ([0-9]+) with position ([0-9]+)" line)
      (let [[_ a b] (re-matches #"swap position ([0-9]+) with position ([0-9]+)" line) a (idx a) b (idx b)] (apply str (assoc (vec s) a (nth s b) b (nth s a))))
      (re-matches #"swap letter (.) with letter (.)" line)
      (let [[_ a b] (re-matches #"swap letter (.) with letter (.)" line) a (letter a) b (letter b)] (apply str (map #(cond (= % a) b (= % b) a :else %) s)))
      (re-matches #"rotate (left|right) ([0-9]+) steps?" line)
      (let [[_ dir n] (re-matches #"rotate (left|right) ([0-9]+) steps?" line)] (rotate s (* (bigint n) (if (= dir "left") -1 1) (if inverse -1 1))))
      (re-matches #"rotate based on position of letter (.)" line)
      (let [[_ c] (re-matches #"rotate based on position of letter (.)" line) _ (letter c)]
        (if inverse
          (let [candidates (distinct (filter #(= s (apply-op % line false)) (map #(rotate s %) (range (count s)))))]
            (when-not (= 1 (count candidates)) (throw (ex-info "Ambiguous or impossible rotate inversion" {}))) (first candidates))
          (let [i (str/index-of s c)] (rotate s (+ 1 i (if (>= i 4) 1 0))))))
      (re-matches #"reverse positions ([0-9]+) through ([0-9]+)" line)
      (let [[_ a b] (re-matches #"reverse positions ([0-9]+) through ([0-9]+)" line) a (idx a) b (idx b)]
        (when (> a b) (throw (ex-info "Reversed bounds" {}))) (str (subs s 0 a) (apply str (reverse (subs s a (inc b)))) (subs s (inc b))))
      (re-matches #"move position ([0-9]+) to position ([0-9]+)" line)
      (let [[_ a b] (re-matches #"move position ([0-9]+) to position ([0-9]+)" line) a (idx a) b (idx b) [a b] (if inverse [b a] [a b])
            c (nth s a) rest (str (subs s 0 a) (subs s (inc a)))] (str (subs rest 0 b) c (subs rest b)))
      :else (throw (ex-info "Invalid instruction" {:line line})))))
(defn solve [source password inverse]
  (when-not (and (seq password) (= (count password) (count (set password)))) (throw (ex-info "Password requires distinct letters" {})))
  (let [lines (remove str/blank? (map str/trim (str/split-lines source)))]
    (reduce #(apply-op %1 %2 inverse) password (if inverse (reverse lines) lines))))
(assert (= "hcdefgba" (solve "swap position 0 with position 7\nmove position 1 to position 6" "abcdefgh" false)))
(let [op "rotate based on position of letter d"] (assert (= "abcdefgh" (solve op (solve op "abcdefgh" false) true))))
(assert (try (solve "rotate based on position of letter a" "abcde" true) false (catch Exception _ true)))
(println (str "Clojure: " (solve (slurp "../input.txt") "abcdefgh" false)))
