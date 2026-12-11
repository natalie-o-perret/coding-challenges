(require '[clojure.string :as str])
(defn max-geodes [[_ ore clay obs-ore obs-clay geo-ore geo-obs] minutes]
  (let [costs [[ore 0 0] [clay 0 0] [obs-ore obs-clay 0] [geo-ore 0 geo-obs]]
        limits (mapv #(apply max (map (fn [cost] (cost %)) costs)) (range 3))
        cache (atom {})]
    (letfn [(search [time stock robots]
              (let [stock (mapv (fn [i] (min (stock i) (max 0 (- (* time (limits i)) (* (robots i) (dec time)))))) (range 3))
                    key [time stock robots]]
                (if-let [answer (get @cache key)] answer
                        (let [answer (reduce (fn [best kind]
                                               (if (and (< kind 3) (>= (robots kind) (limits kind))) best
                                                   (let [waits (mapv (fn [i]
                                                                       (let [need (- (get-in costs [kind i]) (stock i)) production (robots i)]
                                                                         (cond (<= need 0) 0 (zero? production) nil :else (quot (+ need production -1) production)))) (range 3))]
                                                     (if (some nil? waits) best
                                                         (let [elapsed (inc (apply max waits)) left (- time elapsed)
                                                               upper (+ (* (robots 3) elapsed) (* (+ (robots 3) (if (= kind 3) 1 0)) left) (quot (* left (dec left)) 2))]
                                                           (if (or (<= left 0) (<= upper best)) best
                                                               (max best (+ (* (robots 3) elapsed)
                                                                            (search left (mapv (fn [i] (- (+ (stock i) (* (robots i) elapsed)) (get-in costs [kind i]))) (range 3)) (update robots kind inc))))))))))
                                             (* (robots 3) time) [3 2 1 0])]
                          (swap! cache assoc key answer) answer))))]
      (search minutes [0 0 0] [1 0 0 0]))))
(defn solve [s part]
  (let [blueprints (mapv #(mapv parse-long (re-seq #"\d+" %)) (str/split-lines (str/trim s)))]
    (if (= part 1) (reduce + (map #(* (first %) (max-geodes % 24)) blueprints))
        (reduce *' (map #(max-geodes % 32) (take 3 blueprints))))))
