(ns aoc2021.day24 (:require [aoc2021.util :as u] [clojure.string :as str]))
(def registers #{"w" "x" "y" "z"})
(defn parse-program [s]
  (mapv (fn [line]
          (let [tokens (str/split line #" ") [op a b] tokens]
            (when-not (and (registers a) (if (= op "inp") (= 2 (count tokens))
                                             (and (#{"add" "mul" "div" "mod" "eql"} op) (= 3 (count tokens))
                                                  (or (registers b) (re-matches #"-?\d+" b))))) (u/fail "Invalid ALU instruction"))
            [op a (when b (if (registers b) b (u/number b)))])) (u/lines s)))
(defn execute [program regs digits]
  (loop [code program regs regs digits digits]
    (if-let [[op a b] (first code)]
      (if (= op "inp")
        (do (when-not (and (seq digits) (<= 1 (first digits) 9)) (u/fail "Invalid ALU digit"))
            (recur (next code) (assoc regs a (first digits)) (next digits)))
        (let [x (regs a) y (if (string? b) (regs b) b)
              value (case op "add" (+' x y) "mul" (*' x y)
                          "div" (do (when (zero? y) (u/fail "Division by zero")) (quot x y))
                          "mod" (do (when (or (neg? x) (not (pos? y))) (u/fail "Invalid ALU modulo")) (mod x y))
                          "eql" (if (= x y) 1 0))]
          (recur (next code) (assoc regs a value) digits)))
      (do (when (seq digits) (u/fail "Unused ALU digits")) regs))))
(def initial {"w" 0N "x" 0N "y" 0N "z" 0N})
(defn monad-constants [blocks]
  (let [template [["inp" "w" nil] ["mul" "x" 0] ["add" "x" "z"] ["mod" "x" 26]
                  ["div" "z" :a] ["add" "x" :b] ["eql" "x" "w"] ["eql" "x" 0]
                  ["mul" "y" 0] ["add" "y" 25] ["mul" "y" "x"] ["add" "y" 1]
                  ["mul" "z" "y"] ["mul" "y" 0] ["add" "y" "w"] ["add" "y" :c]
                  ["mul" "y" "x"] ["add" "z" "y"]]]
    (when (every? #(and (= 18 (count %))
                        (every? true? (map (fn [[op a b] [top ta tb]]
                                             (and (= op top) (= a ta) (if (keyword? tb) (integer? b) (= b tb)))) % template))) blocks)
      (let [constants (mapv #(mapv (fn [i] (get-in % [i 2])) [4 5 15]) blocks)]
        (when (every? (fn [[a b c]] (and (#{1 26} a) (<= 0 c 16) (if (= a 1) (> b 9) (neg? b)))) constants) constants)))))
(defn analyse [constants maximum]
  (loop [i 0 stack [] digits (vec (repeat (count constants) 0))]
    (if (= i (count constants)) (when (empty? stack) digits)
        (let [[a b c] (constants i)]
          (if (= a 1) (recur (inc i) (conj stack [i c]) digits)
              (when-let [[j previous] (peek stack)]
                (let [delta (+ previous b) choices (filter #(<= 1 (+ % delta) 9) (if maximum (range 9 0 -1) (range 1 10)))]
                  (when-let [d (first choices)] (recur (inc i) (pop stack) (assoc digits j d i (+ d delta)))))))))))
(defn solve [s part]
  (let [program (parse-program s) maximum (= part 1)
        [prelude rest] (split-with #(not= "inp" (first %)) program)
        blocks (loop [code rest blocks []]
                 (if (empty? code) blocks
                     (let [[body tail] (split-with #(not= "inp" (first %)) (next code))]
                       (recur tail (conj blocks (vec (cons (first code) body)))))))
        _ (when (empty? blocks) (u/fail "ALU program needs input"))
        constants (when (empty? prelude) (monad-constants blocks))
        fast (when constants (analyse constants maximum))
        answer (if fast (apply str fast)
                   (let [states (reduce (fn [states block]
                                          (reduce-kv (fn [next regs prefix]
                                                       (reduce (fn [next d]
                                                                 (if-let [regs (try (execute block regs [d]) (catch clojure.lang.ExceptionInfo _ nil))]
                                                                   (let [candidate (str prefix d) old (get next regs)]
                                                                     (if (or (nil? old) (if maximum (pos? (compare candidate old)) (neg? (compare candidate old))))
                                                                       (assoc next regs candidate) next)) next)) next (range 1 10))) {} states))
                                        {(execute prelude initial []) ""} blocks)
                         accepted (map val (filter #(zero? (get (key %) "z")) states))]
                     (when (empty? accepted) (u/fail "No accepted model number"))
                     (reduce #(if (if maximum (pos? (compare %1 %2)) (neg? (compare %1 %2))) %1 %2) accepted)))]
    (when-not (zero? (get (execute program initial (map #(u/number (str %)) answer)) "z")) (u/fail "Model number verification failed"))
    answer))
(defn check []
  (assert (= [7 9] (analyse [[1 11 5] [26 -3 7]] true)))
  (assert (= [1 3] (analyse [[1 11 5] [26 -3 7]] false)))
  (assert (= "99" (solve "inp w\ninp x\nmul z 0" 1)))
  (assert (= "11" (solve "inp w\ninp x\nmul z 0" 2)))
  (assert (= -2 (get (execute (parse-program "inp x\ndiv x -2") initial [5]) "x")))
  (assert (= "9" (solve "inp w\nadd x w\nadd x -5\ndiv z x" 1)))
  (assert (try (execute (parse-program "inp w") initial [0]) false (catch clojure.lang.ExceptionInfo _ true))))
