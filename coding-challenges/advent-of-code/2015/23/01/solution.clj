(require '[clojure.string :as str])

(defn register [name]
  (case name "a" 0 "b" 1 (throw (ex-info "Invalid register" {:register name}))))

(defn instruction [line]
  (let [[op arg offset :as parts] (str/split (str/trim (str/replace line "," " ")) #"\s+")]
    (cond
      (and (#{"hlf" "tpl" "inc"} op) (= 2 (count parts))) [op (register arg) 0]
      (and (= "jmp" op) (= 2 (count parts))) [op 0 (Long/parseLong arg)]
      (and (#{"jie" "jio"} op) (= 3 (count parts))) [op (register arg) (Long/parseLong offset)]
      :else (throw (ex-info "Invalid instruction" {:line line})))))

(defn execute [source initial-a]
  (assert (<= 0 initial-a))
  (let [program (mapv instruction (remove str/blank? (str/split-lines source)))]
    (loop [ip 0 registers [(bigint initial-a) 0N]]
      (if (or (< ip 0) (>= ip (count program))) registers
          (let [[op r offset] (program ip)
                jump? (or (= op "jmp") (and (= op "jie") (even? (registers r)))
                          (and (= op "jio") (= 1 (registers r))))
                next (case op
                       "hlf" (update registers r quot 2)
                       "tpl" (update registers r *' 3)
                       "inc" (update registers r inc') registers)]
            (recur (+ ip (if jump? offset 1)) next))))))

(assert (= [2 0] (execute "inc a\njio a, +2\ntpl a\ninc a\n" 0)))
(assert (= [1 1] (execute "inc a\ntpl a\ninc a\nhlf a\njio a, +2\njmp -2\ninc b\n" 0)))
(assert (= [0 1] (execute "jie a, +2\ninc b\ninc b\n" 0)))
(assert (= [1 2] (execute "jie a, +2\ninc b\ninc b\n" 1)))
(assert (= [0 0] (execute "jmp -1\ninc b\n" 0)))
(assert (= [0 2] (execute "jio a, +2\ninc b\ninc b\n" 0)))
(assert (= [1 1] (execute "jio a, +2\ninc b\ninc b\n" 1)))
(println (str "Clojure: " (second (execute (slurp "../input.txt") 0))))
