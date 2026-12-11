(require '[clojure.string :as s] '[clojure.set :as sets])
(defn solve [text part]
  (let [graph (reduce (fn [g line]
                        (let [[a b :as edge] (s/split line #"-")]
                          (assert (and (= 2 (count edge)) (seq a) (seq b) (not= a b)))
                          (-> g (update a (fnil conj #{}) b) (update b (fnil conj #{}) a))))
                      {} (s/split-lines (s/trim text)))
        nodes (sort (keys graph))]
    (if (= part 1)
      (str (count (for [a nodes b nodes :when (and (neg? (compare a b)) ((graph a) b))
                        c nodes :when (and (neg? (compare b c)) ((graph a) c) ((graph b) c)
                                           (some #(s/starts-with? % "t") [a b c]))] [a b c])))
      (let [best (atom [])]
        (letfn [(search [clique candidates]
                  (when (or (> (count clique) (count @best))
                            (and (= (count clique) (count @best)) (neg? (compare clique @best))))
                    (reset! best clique))
                  (loop [remaining candidates]
                    (when (and (seq remaining) (>= (+ (count clique) (count remaining)) (count @best)))
                      (let [v (first remaining)]
                        (search (conj clique v) (filter (graph v) (rest remaining)))
                        (recur (rest remaining))))))]
          (search [] nodes))
        (s/join "," @best)))))
