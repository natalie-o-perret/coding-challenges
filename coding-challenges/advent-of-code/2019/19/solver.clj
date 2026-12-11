(load-file "../../intcode.clj")
(require '[aoc2019.intcode :as ic])

(defn beam [program x y]
  (let [result (ic/execute program [x y])]
    (when (not (#{[0] [1]} result)) (throw (ex-info "Beam must return one boolean" {})))
    (= result [1])))

(defn square [probe size]
  (when (<= size 0) (throw (ex-info "Invalid square size" {})))
  (loop [diagonal 0 previous [] older []]
    (let [[current answer] (reduce (fn [[current answer] x]
                                     (let [y (- diagonal x)
                                           edge (if (probe x y) (inc (min (get previous (dec x) 0) (get previous x 0) (get older (dec x) 0))) 0)]
                                       [(conj current edge) (or answer (when (>= edge size) (+ (* (+ x 1 (- size)) 10000) y 1 (- size))))]))
                                   [[] nil] (range (inc diagonal)))]
      (if (some? answer) answer (recur (inc diagonal) current previous)))))

(defn answer [text part2]
  (let [program (ic/parse text) probe #(beam program %1 %2)]
    (if part2 (square probe 100) (count (for [y (range 50) x (range 50) :when (probe x y)] 1)))))

(defn checks []
  (ic/self-test)
  (assert (= 20000 (square >= 3)))
  (assert (= 20003 (square #(and (>= %1 2) (>= %2 1) (not= [%1 %2] [3 2])) 2)))
  (assert (beam (ic/parse "3,100,3,101,7,100,101,102,1008,102,0,102,4,102,99") 4 3)))
