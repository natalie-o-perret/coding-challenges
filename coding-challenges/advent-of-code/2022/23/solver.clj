(require '[clojure.string :as str])
(def elf-checks [[[0 -1] [-1 -1] [1 -1]] [[0 1] [-1 1] [1 1]] [[-1 0] [-1 -1] [-1 1]] [[1 0] [1 -1] [1 1]]])
(defn solve [s part]
  (let [rows (str/split-lines (str/trim s)) initial (set (for [y (range (count rows)) x (range (count (rows y))) :when (= \# (get-in rows [y x]))] [x y]))]
    (loop [elves initial round 0]
      (if (and (= part 1) (= round 10))
        (- (* (inc (- (apply max (map first elves)) (apply min (map first elves))))
              (inc (- (apply max (map second elves)) (apply min (map second elves))))) (count elves))
        (let [proposals (into {} (for [elf elves]
                                   [elf (if (not-any? #(elves (mapv + elf %)) (for [x [-1 0 1] y [-1 0 1] :when (not= [x y] [0 0])] [x y])) elf
                                            (if-let [checks (first (filter #(not-any? (fn [delta] (elves (mapv + elf delta))) %) (map #(elf-checks (mod (+ round %) 4)) (range 4))))]
                                              (mapv + elf (first checks)) elf))]))
              counts (frequencies (vals proposals))
              next (set (map (fn [[elf target]] (if (= 1 (counts target)) target elf)) proposals))]
          (if (and (= part 2) (= next elves)) (inc round) (recur next (inc round))))))))
