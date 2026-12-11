(ns aoc2017.vm
  (:require [clojure.string :as str]))

(defn operand [token]
  (cond
    (re-matches #"[a-z]" token) token
    (re-matches #"[+-]?[0-9]+" token) (bigint token)
    :else (throw (ex-info "Invalid operand" {}))))

(defn parse [source]
  (mapv
   (fn [line]
     (let [[op & args] (str/split (str/trim line) #"\s+")
           unary (#{"snd" "rcv"} op)]
       (when-not (#{"snd" "rcv" "set" "add" "sub" "mul" "mod" "jgz" "jnz"} op)
         (throw (ex-info "Invalid instruction" {})))
       (when-not (= (count args) (if unary 1 2))
         (throw (ex-info "Invalid instruction arity" {})))
       (let [x (operand (first args)) y (if unary 0N (operand (second args)))]
         (when (and (#{"set" "add" "sub" "mul" "mod"} op) (not (string? x)))
           (throw (ex-info "Destination must be a register" {})))
         [op x y])))
   (remove str/blank? (str/split-lines source))))

(defn value [registers arg] (if (string? arg) (get registers arg 0N) arg))

(defn advance [[op x y] registers ip]
  (let [a (value registers x) b (value registers y)]
    (case op
      "set" [(assoc registers x b) (inc' ip)]
      "add" [(assoc registers x (+' a b)) (inc' ip)]
      "sub" [(assoc registers x (-' a b)) (inc' ip)]
      "mul" [(assoc registers x (*' a b)) (inc' ip)]
      "mod" (do (when (zero? b) (throw (ex-info "Modulo by zero" {})))
                [(assoc registers x (rem a b)) (inc' ip)])
      "jgz" [registers (+' ip (if (pos? a) b 1))]
      "jnz" [registers (+' ip (if (zero? a) 1 b))]
      (throw (ex-info "Unexpected message instruction" {})))))

(defn recover [source]
  (let [program (parse source)]
    (loop [ip 0 registers {} sound nil]
      (when-not (<= 0 ip (dec (count program)))
        (throw (ex-info "Program terminated without recovery" {})))
      (let [[op x :as ins] (nth program (int ip))]
        (case op
          "snd" (recur (inc' ip) registers (value registers x))
          "rcv" (if (zero? (value registers x))
                  (recur (inc' ip) registers sound)
                  (if (some? sound) sound (throw (ex-info "Recovery before sound" {}))))
          (let [[registers ip] (advance ins registers ip)] (recur ip registers sound)))))))

(defn step-process [program {:keys [ip registers queue sent] :as process}]
  (if-not (<= 0 ip (dec (count program)))
    [process nil false]
    (let [[op x :as ins] (nth program (int ip))]
      (case op
        "snd" [(assoc process :ip (inc' ip) :sent (inc' sent)) (value registers x) true]
        "rcv" (if (empty? queue) [process nil false]
                  [(assoc process :ip (inc' ip) :registers (assoc registers x (peek queue)) :queue (pop queue)) nil true])
        (let [[registers ip] (advance ins registers ip)]
          [(assoc process :ip ip :registers registers) nil true])))))

(defn duet [source]
  (let [program (parse source)
        initial (fn [p] {:ip 0 :registers {"p" p} :queue clojure.lang.PersistentQueue/EMPTY :sent 0N})]
    (when (some (fn [[op x _]] (and (= op "rcv") (not (string? x)))) program)
      (throw (ex-info "Receive destination must be a register" {})))
    (loop [processes [(initial 0N) (initial 1N)]]
      (let [[processes progress]
            (reduce (fn [[processes progress] p]
                      (let [[process message moved] (step-process program (processes p))
                            processes (assoc processes p process)
                            processes (if (some? message) (update-in processes [(- 1 p) :queue] conj message) processes)]
                        [processes (or progress moved)]))
                    [processes false] [0 1])]
        (if progress (recur processes) (:sent (processes 1)))))))

(defn execute [program initial]
  (when (some #(#{"snd" "rcv"} (first %)) program)
    (throw (ex-info "Message instruction in coprocessor" {})))
  (loop [ip 0 registers {"a" initial} multiplications 0N]
    (if (<= 0 ip (dec (count program)))
      (let [[op :as ins] (nth program (int ip))
            [registers ip] (advance ins registers ip)]
        (recur ip registers (if (= op "mul") (inc' multiplications) multiplications)))
      [multiplications (get registers "h" 0N)])))

(defn mul-count [source] (first (execute (parse source) 0N)))

(def template
  (parse "set b 0
set c b
jnz a 2
jnz 1 5
mul b 0
sub b 0
set c b
sub c 0
set f 1
set d 2
set e 2
set g d
mul g e
sub g b
jnz g 2
set f 0
sub e -1
set g e
sub g b
jnz g -8
sub d -1
set g d
sub g b
jnz g -13
jnz f 2
sub h -1
set g b
sub g c
jnz g 2
jnz 1 3
sub b 0
jnz 1 -23"))

(defn composite? [n]
  (loop [d 2N]
    (cond (> d (quot n d)) false (zero? (rem n d)) true :else (recur (inc' d)))))

(defn coprocessor [source]
  (let [program (parse source)
        matches (and (= (count program) (count template))
                     (every? true? (map-indexed
                                    (fn [i [op x y]]
                                      (let [[top tx ty] (template i)]
                                        (and (= op top) (= x tx) (if (#{0 4 5 7 30} i) (integer? y) (= y ty)))))
                                    program)))
        literal (fn [i] (nth (program i) 2))]
    (if matches
      (let [start (-' (*' (literal 0) (literal 4)) (literal 5))
            end (-' start (literal 7)) step (-' (literal 30))]
        ;; The whole template and terminating bounds prove the factor-loop rewrite.
        (if (and (<= 3 start end) (pos? step) (zero? (rem (-' end start) step)))
          (reduce (fn [total n] (if (composite? n) (inc' total) total)) 0N (range start (inc' end) step))
          (second (execute program 1N))))
      (second (execute program 1N)))))
