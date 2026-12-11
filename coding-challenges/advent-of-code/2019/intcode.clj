(ns aoc2019.intcode
  (:require [clojure.string :as str]))

(defn parse [source]
  (mapv (fn [word]
          (when-not (re-matches #"[+-]?\d+" (str/trim word))
            (throw (ex-info "invalid Intcode word" {:word word})))
          (bigint (str/trim word)))
        (str/split (str/trim source) #"," -1)))

(defn machine [program]
  {:memory (into {} (map-indexed vector program))
   :input clojure.lang.PersistentQueue/EMPTY :ip 0 :base 0 :halted false})

(defn enqueue [vm values] (update vm :input into values))

(defn read-memory [vm address]
  (when (neg? address) (throw (ex-info "negative Intcode address" {:address address})))
  (get (:memory vm) address 0))

(defn write-memory [vm address value]
  (when (neg? address) (throw (ex-info "negative Intcode address" {:address address})))
  (assoc-in vm [:memory address] value))

(defn- address [vm instruction offset writing]
  (let [raw (read-memory vm (+' (:ip vm) offset))
        mode (mod (quot instruction (case offset 1 100 2 1000 3 10000)) 10)
        result (case (int mode)
                 0 raw
                 2 (+' (:base vm) raw)
                 1 (if writing
                     (throw (ex-info "invalid Intcode write mode" {}))
                     (+' (:ip vm) offset))
                 (throw (ex-info "invalid Intcode parameter mode" {:mode mode})))]
    (when (neg? result) (throw (ex-info "negative Intcode address" {:address result})))
    result))

(defn run-limited [vm budget]
  (loop [vm vm steps 0]
    (cond
      (:halted vm) [vm :halted nil]
      (>= steps budget) [vm :running nil]
      :else
      (let [instruction (read-memory vm (:ip vm))
            _ (when (neg? instruction) (throw (ex-info "negative Intcode instruction" {})))
            opcode (int (mod instruction 100))
            value #(read-memory vm (address vm instruction % false))
            advance #(update %1 :ip +' %2)]
        (case opcode
          99 [(assoc vm :halted true) :halted nil]
          (1 2 7 8)
          (let [a (value 1) b (value 2) target (address vm instruction 3 true)
                result (case opcode 1 (+' a b) 2 (*' a b) 7 (if (< a b) 1 0) 8 (if (= a b) 1 0))]
            (recur (advance (write-memory vm target result) 4) (inc steps)))
          3 (let [target (address vm instruction 1 true)]
              (if (empty? (:input vm)) [vm :blocked nil]
                  (recur (-> vm
                             (write-memory target (peek (:input vm)))
                             (update :input pop)
                             (advance 2))
                         (inc steps))))
          4 [(advance vm 2) :output (value 1)]
          (5 6) (let [a (value 1) b (value 2)
                      jump (= (not (zero? a)) (= opcode 5))]
                  (when (and jump (neg? b)) (throw (ex-info "negative Intcode jump" {})))
                  (recur (if jump (assoc vm :ip b) (advance vm 3)) (inc steps)))
          9 (recur (advance (update vm :base +' (value 1)) 2) (inc steps))
          (throw (ex-info "invalid Intcode opcode" {:opcode opcode})))))))

(defn run [vm]
  (loop [vm vm]
    (let [[next state value] (run-limited vm Long/MAX_VALUE)]
      (if (= state :running) (recur next) [next state value]))))

(defn execute [program inputs]
  (loop [vm (enqueue (machine program) inputs) outputs []]
    (let [[next state value] (run vm)]
      (case state
        :output (recur next (conj outputs value))
        :halted outputs
        (throw (ex-info "Intcode requested more input" {}))))))

(defn self-test []
  (let [compare (parse "3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31,1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104,999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99")]
    (doseq [[input expected] [[7 999] [8 1000] [9 1001]]]
      (assert (= [expected] (execute compare [input])))))
  (let [queued (enqueue (machine [3 0 3 1 4 0 4 1 99]) [42 9])
        [next state value] (run queued)]
    (assert (= [:output 42] [state value]))
    (assert (= [:output 42] (vec (rest (run queued)))))
    (assert (= [:output 9] (vec (rest (run next))))))
  (let [quine (parse "109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99")]
    (assert (= quine (execute quine []))))
  (assert (= [1219070632396864N] (execute (parse "1102,34915192,34915192,7,4,7,99,0") [])))
  (let [[vm state _] (run (machine (parse "109,1000000000,203,7,204,7,99")))
        [next state42 value42] (run (enqueue vm [42]))
        [_ state9 value9] (run (enqueue vm [9]))]
    (assert (= :blocked state))
    (assert (= [:output 42] [state42 value42]))
    (assert (= [:output 9] [state9 value9]))
    (assert (= :halted (second (run next)))))
  (assert (= [0] (execute [4 1000000000 99] [])))
  (assert (= :running (second (run-limited (machine [1105 1 0]) 10))))
  (doseq [bad [[42] [103 0 99] [109 -1 204 0 99] [1105 1 -1]]]
    (assert (try (run (machine bad)) false (catch clojure.lang.ExceptionInfo _ true)))))
