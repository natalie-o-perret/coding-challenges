(ns aoc2016.assembunny
  (:require [clojure.string :as str]))

(defn- operand [text]
  (cond
    (re-matches #"[a-d]" text) (keyword text)
    (re-matches #"[+-]?\d+" text) (bigint text)
    :else (throw (ex-info "Invalid operand" {:operand text}))))

(defn- parse [text]
  (let [code (mapv (fn [line]
                     (let [[op & args] (str/split (str/trim line) #"\s+")
                           arity ({"cpy" 2 "jnz" 2 "inc" 1 "dec" 1 "tgl" 1 "out" 1} op)]
                       (when (or (nil? arity) (not= arity (count args)))
                         (throw (ex-info "Invalid instruction" {:line line})))
                       (into [(keyword op)] (map operand args))))
                   (remove str/blank? (str/split-lines text)))]
    (when (empty? code) (throw (ex-info "Empty program" {})))
    code))

(defn- value [registers x] (if (keyword? x) (registers x) x))

(defn- optimise [code registers ip]
  (or
   (when (< (+ ip 5) (count code))
     (let [[p q r s t u] (subvec code ip (+ ip 6))
           [_ x y] p, [_ a] q, [_ b] r, [_ d] t]
       (when (and (= :cpy (first p)) (= :inc (first q)) (= :dec (first r)) (= :dec (first t))
                  (= s [:jnz b -2]) (= u [:jnz d -5]) (= y b)
                  (every? keyword? [a b d]) (= 3 (count (set [a b d])))
                  (not (contains? #{a b d} x)) (pos? (value registers x)) (pos? (registers d)))
         ;; Only collapse the current code when both independent counters terminate.
         [(-> registers (update a +' (*' (value registers x) (registers d))) (assoc b 0 d 0)) 6])))
   (when (< (+ ip 2) (count code))
     (let [[p q r] (subvec code ip (+ ip 3)), [_ a] p, [_ b] q]
       (when (and (= :inc (first p)) (= :dec (first q)) (= r [:jnz b -2])
                  (keyword? a) (keyword? b) (not= a b) (pos? (registers b)))
         [(-> registers (update a +' (registers b)) (assoc b 0)) 3])))))

(defn- execute [text initial-a initial-c clock? optimise?]
  (loop [code (parse text), registers {:a initial-a :b 0 :c initial-c :d 0}
         ip 0, expected 0, emitted 0, seen {}]
    (if (or (neg? ip) (>= ip (count code)))
      [(:a registers) false]
      (let [state [ip registers code expected]]
        (if (and clock? (contains? seen state))
          [(:a registers) (> emitted (seen state))]
          (let [seen (if clock? (assoc seen state emitted) seen)
                fast (when optimise? (optimise code registers (int ip)))]
            (if fast
              (recur code (first fast) (+' ip (second fast)) expected emitted seen)
              (let [[op x y] (code (int ip))
                    v (value registers x)]
                (case op
                  :cpy (recur code (if (keyword? y) (assoc registers y v) registers) (inc' ip) expected emitted seen)
                  :inc (recur code (if (keyword? x) (update registers x inc') registers) (inc' ip) expected emitted seen)
                  :dec (recur code (if (keyword? x) (update registers x dec') registers) (inc' ip) expected emitted seen)
                  :jnz (recur code registers (+' ip (if (zero? v) 1 (value registers y))) expected emitted seen)
                  :tgl (let [target (+' ip v)
                             updated (if (<= 0 target (dec (count code)))
                                       (update-in code [(int target) 0]
                                                  (fn [old]
                                                    (if (= 2 (count (code (int target))))
                                                      (if (= old :inc) :dec :inc)
                                                      (if (= old :jnz) :cpy :jnz)))) code)]
                         (recur updated registers (inc' ip) expected emitted seen))
                  :out (cond
                         (not clock?) (recur code registers (inc' ip) expected emitted seen)
                         (not= v expected) [(:a registers) false]
                         :else (recur code registers (inc' ip) (- 1 expected) (inc' emitted) seen)))))))))))

(defn run [text initial-a initial-c] (first (execute text initial-a initial-c false true)))
(defn solve [text initial-c] (run text 0 initial-c))
(defn is-clock [text seed] (second (execute text seed 0 true true)))
(defn clock-seed [text] (first (filter #(is-clock text %) (iterate inc' 1))))

(defn self-test []
  (assert (= 42 (solve "cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a" 0)))
  (assert (= 3 (run "cpy 2 a\ntgl a\ntgl a\ntgl a\ncpy 1 a\ndec a\ndec a" 0 0)))
  (assert (= 1 (run "cpy 1 2\ninc 2\ninc a" 0 0)))
  (assert (= 2 (run "inc a\ntgl 9223372036854775807\ninc a\njnz 1 9223372036854775807" 0 0)))
  (doseq [code ["cpy 3 b\ncpy 2 d\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5"
                "cpy 2 b\ncpy 2 d\ncpy b c\ninc b\ndec c\njnz c -2\ndec d\njnz d -5\ncpy b a"
                "cpy 3 b\ncpy 2 d\ntgl 2\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5"]]
    (assert (= (first (execute code 0 0 false true)) (first (execute code 0 0 false false)))))
  (assert (is-clock "out 0\nout 1\njnz 1 -2" 1))
  (assert (not (is-clock "out 0\nout 1" 1)))
  (assert (not (is-clock "out 0\nout 1\ntgl -2\njnz 1 -3" 1)))
  (assert (not (is-clock "jnz 1 0" 1)))
  (assert (not (is-clock "cpy 100 b\nout 0\nout 1\ndec b\njnz b -3\nout 0\nout 0" 1)))
  (assert (= 1 (clock-seed "dec a\nout a\ninc a\nout a\njnz 1 -4")))
  (assert (= 1 (clock-seed "out 0\nout 1\njnz 1 -2"))))
