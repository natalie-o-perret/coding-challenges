(ns plants (:require [clojure.string :as s]))

(defn mask [text] (reduce (fn [n c] (+ (* 2 n) (if (= c \#) 1 0))) 0 text))

(defn parse [text]
  (let [lines (s/split-lines (s/trim text))
        m (re-matches #"initial state: ([.#]+)" (first lines))]
    (assert m "Invalid initial state")
    (let [rules (mapv (fn [line] (let [r (re-matches #"([.#]{5}) => ([.#])" line)] (assert r "Invalid rule") [(mask (second r)) (nth r 2)])) (remove s/blank? (rest lines)))
          live (set (map first (filter #(= "#" (second %)) rules)))]
      (assert (= (count rules) (count (set (map first rules)))) "Duplicate rule")
      (assert (not (live 0)) "Infinite plant background")
      [(into (sorted-set) (keep-indexed (fn [i c] (when (= c \#) (bigint i))) (second m))) live])))

(defn grow [initial rules target]
  (loop [state initial generation 0N seen {}]
    (if (or (= generation target) (empty? state))
      (reduce + 0N state)
      (let [origin (first state)
            shape (mapv #(- % origin) state)
            [old-gen old-origin] (get seen shape [generation origin])
            count (if (= generation old-gen) 0 (quot (- target generation) (- generation old-gen)))]
        (if (pos? count)
          (recur (into (sorted-set) (map #(+ % (* count (- origin old-origin))) state))
                 (+ generation (* count (- generation old-gen)))
                 {})
          (let [next-state
                (into (sorted-set)
                      (for [i (range (- (first state) 2) (+ (last state) 3))
                            :let [key (reduce (fn [n d] (+ (* 2 n) (if (state (+ i d)) 1 0)))
                                              0 (range -2 3))]
                            :when (rules key)]
                        i))]
            (recur next-state (inc generation) (assoc seen shape [generation origin]))))))))

(defn checks []
  (assert (= -10 (grow (sorted-set 0N) #{2 4 6} 20)))
  (assert (= -25000000000N (grow (sorted-set 0N) #{2 4 6} 50000000000N)))
  (assert (= 50000000000N (grow (sorted-set 0N) #{8} 50000000000N)))
  (assert (= -50000000000N (grow (sorted-set 0N) #{2} 50000000000N)))
  (assert (= 0 (grow (sorted-set 0N) #{} 20))))
