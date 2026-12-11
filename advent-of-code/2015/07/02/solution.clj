(ns solution
  (:require [clojure.string :as str]))

(defn wire? [value] (boolean (re-matches #"[a-z]+" value)))

(defn check-operand [value]
  (when-not (or (wire? value)
                (and (re-matches #"[0-9]+" value) (<= (bigint value) 65535)))
    (throw (ex-info "Invalid operand" {:value value}))))

(defn parse [source]
  (reduce
   (fn [circuit line]
     (let [tokens (str/split (str/trim line) #"\s+")
           size (count tokens)]
       (when-not (and (>= size 3) (= "->" (nth tokens (- size 2))) (wire? (last tokens)))
         (throw (ex-info "Invalid instruction" {:line line})))
       (let [wire (last tokens)
             expression (subvec tokens 0 (- size 2))]
         (cond
           (= 1 (count expression)) (check-operand (first expression))
           (and (= 2 (count expression)) (= "NOT" (first expression))) (check-operand (second expression))
           (and (= 3 (count expression)) (#{"AND" "OR" "LSHIFT" "RSHIFT"} (second expression)))
           (do (check-operand (first expression)) (check-operand (last expression)))
           :else (throw (ex-info "Invalid expression" {:line line})))
         (when (contains? circuit wire) (throw (ex-info "Duplicate wire" {:wire wire})))
         (assoc circuit wire expression))))
   {} (remove str/blank? (str/split-lines source))))

(defn evaluate [circuit]
  (let [cache (atom {})
        visiting (atom #{})]
    (letfn [(resolve-wire [wire]
              (cond
                (re-matches #"[0-9]+" wire) (Long/parseLong wire)
                (contains? @cache wire) (get @cache wire)
                :else
                (do
                  (when-not (contains? circuit wire) (throw (ex-info "Missing wire" {:wire wire})))
                  (when (@visiting wire) (throw (ex-info "Circuit cycle" {:wire wire})))
                  (swap! visiting conj wire)
                  (let [expression (get circuit wire)
                        value
                        (case (count expression)
                          1 (resolve-wire (first expression))
                          2 (bit-not (resolve-wire (second expression)))
                          3 (let [[left op right] expression
                                  l (resolve-wire left)
                                  r (resolve-wire right)]
                              (case op
                                "AND" (bit-and l r)
                                "OR" (bit-or l r)
                                "LSHIFT" (if (>= r 16) 0 (bit-shift-left l r))
                                "RSHIFT" (if (>= r 16) 0 (unsigned-bit-shift-right l r)))))]
                    (swap! visiting disj wire)
                    (swap! cache assoc wire (bit-and value 65535))
                    (get @cache wire)))))]
      (doseq [wire (keys circuit)] (resolve-wire wire))
      @cache)))

(defn solve [source]
  (let [circuit (parse source)
        first-value (or (get (evaluate circuit) "a") (throw (ex-info "Missing wire" {:wire "a"})))
        values (evaluate (assoc circuit "b" [(str first-value)]))]
    (get values "a")))

(let [sample (evaluate (parse "123 -> x\n456 -> y\nx AND y -> d\nx OR y -> e\nx LSHIFT 2 -> f\ny RSHIFT 2 -> g\nNOT x -> h\nNOT y -> i"))]
  (assert (= [72 507 492 114 65412 65079] (mapv sample ["d" "e" "f" "g" "h" "i"]))))
(assert (= 4 (solve "b LSHIFT 1 -> a\n1 -> b")))
(assert (= 65534 (solve "65535 LSHIFT 1 -> a")))
(assert (= 0 (solve "1 LSHIFT 16 -> a")))
(assert (= 0 (solve "NOT 65535 -> a")))

(println (str "Clojure: " (solve (slurp "../input.txt"))))
