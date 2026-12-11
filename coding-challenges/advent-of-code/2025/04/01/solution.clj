(require '[clojure.string :as str])

(defn neighbours [[x y]]
  (for [dy [-1 0 1] dx [-1 0 1] :when (or (not= dx 0) (not= dy 0))] [(+ x dx) (+ y dy)]))

(defn accessible-rolls [source repeat?]
  (let [rows (str/split (str/replace source #"[\r\n]+$" "") #"\r?\n" -1)
        width (count (first rows))]
    (when (or (zero? width) (some #(or (not= width (count %)) (not (re-matches #"[.@]+" %))) rows))
      (throw (ex-info "Expected a nonempty rectangular grid of . and @" {})))
    (let [rolls (set (for [y (range (count rows)) x (range width) :when (= \@ (nth (nth rows y) x))] [x y]))
          accessible? (fn [cells point] (< (count (filter cells (neighbours point))) 4))
          initial (vec (filter #(accessible? rolls %) rolls))]
      (if-not repeat? (count initial)
              (loop [cells rolls pending initial removed 0]
                (if (empty? pending) removed
                    (let [point (peek pending) pending (pop pending)]
                      (if-not (contains? cells point) (recur cells pending removed)
                              (let [next-cells (disj cells point)
                                    ready (filter #(and (contains? next-cells %) (accessible? next-cells %)) (neighbours point))]
                                (recur next-cells (into pending ready) (inc removed)))))))))))

(assert (= 4 (accessible-rolls "@@@\n@@@\n@@@" false)))
(assert (= 9 (accessible-rolls "@@@\n@@@\n@@@" true)))
(assert (= 4 (accessible-rolls "@@@@\n@@@@\n@@@@\n@@@@" true)))
(assert (= 3 (accessible-rolls "@..\n.@.\n..@" true)))
(assert (= 0 (accessible-rolls "." true)))
(assert (= 1 (accessible-rolls "@" false)))
(println "Clojure:" (accessible-rolls (slurp "../input.txt") false))
