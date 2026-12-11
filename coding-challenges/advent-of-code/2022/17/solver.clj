(require '[clojure.string :as str])
(def rock-shapes [[[0 0] [1 0] [2 0] [3 0]] [[1 0] [0 1] [1 1] [2 1] [1 2]] [[0 0] [1 0] [2 0] [2 1] [2 2]] [[0 0] [0 1] [0 2] [0 3]] [[0 0] [1 0] [0 1] [1 1]]])
(defn drop-rock [shape jet occupied jets]
  (let [valid? (fn [shape] (every? (fn [[x y :as p]] (and (<= 0 x 6) (> y 0) (not (occupied p)))) shape))]
    (loop [shape shape jet jet lowest (apply min (map second shape))]
      (let [dx (if (= (jets jet) \<) -1 1)
            pushed (mapv #(mapv + % [dx 0]) shape)
            shape (if (valid? pushed) pushed shape)
            down (mapv #(mapv + % [0 -1]) shape)
            lowest (reduce min lowest (map second (concat pushed down)))
            jet (mod (inc jet) (count jets))]
        (if (valid? down) (recur down jet lowest) [shape jet lowest])))))
(defn top-window [occupied top depth]
  (mapv (fn [dy]
          (let [y (- top dy)]
            (reduce (fn [mask x] (if (or (<= y 0) (occupied [x y])) (bit-set mask x) mask)) 0 (range 7))))
        (range depth)))
(defn simulate-tower [s target accelerate?]
  (let [jets (vec (str/trim s)) _ (assert (and (seq jets) (every? #{\< \>} jets)))]
    (loop [n 0 jet 0 occupied #{} top 0 seen {} queries [] depth 64 skipped 0 accelerated false]
      (if (= n target) (+ top skipped)
          (let [[settled jet lowest] (drop-rock (mapv #(mapv + % [2 (+ top 4)]) (rock-shapes (mod n 5))) jet occupied jets)
                top (reduce max top (map second settled))
                occupied (into occupied settled)
                queries (conj queries lowest)
                n (inc n)]
            (if (or accelerated (not accelerate?))
              (recur n jet occupied top seen queries depth skipped accelerated)
              (let [key [(mod n 5) jet (top-window occupied top depth)]]
                (if-let [[old-n old-top] (get seen key)]
                  ;; Identical windows repeat by translation only if the whole period queried nothing below them.
                  (if (> (apply min (subvec queries old-n n)) (- old-top depth))
                    (let [period (- n old-n) cycles (quot (- target n) period)]
                      (recur (+ n (* cycles period)) jet occupied top {} queries depth (* cycles (- top old-top)) true))
                    (recur n jet occupied top {} queries (* 2 depth) skipped false))
                  (recur n jet occupied top (assoc seen key [n top]) queries depth skipped false)))))))))
(defn tower-height [s target] (simulate-tower s target true))
(defn tower-height-literal [s target] (simulate-tower s target false))
(defn solve [s part] (tower-height s (if (= part 1) 2022 1000000000000)))
