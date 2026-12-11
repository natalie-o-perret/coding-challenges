(require '[clojure.string :as str])

(defn parse-track [source]
  (reduce
   (fn [[tracks carts] [x y ch]]
     (let [direction ({\^ 0 \> 1 \v 2 \< 3} ch)
           track (if direction (if (even? direction) \| \-) ch)]
       (when-not (contains? #{\space \- \| \/ \\ \+} track)
         (throw (ex-info "Invalid track" {})))
       [(if (= track \space) tracks (assoc tracks [x y] track))
        (if direction (assoc carts (count carts) {:x x :y y :d direction :turn 0}) carts)]))
   [{} {}]
   (for [[y line] (map-indexed vector (str/split-lines source))
         [x ch] (map-indexed vector line)] [x y ch])))

(defn position [cart] [(:x cart) (:y cart)])

(defn tick [tracks carts last?]
  (loop [ids (sort-by (fn [id] (let [c (carts id)] [(:y c) (:x c)])) (keys carts))
         carts carts
         occupied (into {} (map (fn [[id c]] [(position c) id]) carts))]
    (if-let [id (first ids)]
      (if-let [c (carts id)]
        (let [occupied (dissoc occupied (position c))
              [dx dy] ([[0 -1] [1 0] [0 1] [-1 0]] (:d c))
              c (-> c (update :x + dx) (update :y + dy))
              p (position c)
              track (tracks p)]
          (when-not track (throw (ex-info "Cart left track" {})))
          (if-let [other (occupied p)]
            (if last?
              (recur (rest ids) (dissoc carts id other) (dissoc occupied p))
              {:crash p})
            (let [c (case track
                      \/ (update c :d bit-xor 1)
                      \\ (update c :d #(- 3 %))
                      \+ (-> c (update :d #(mod (+ % (:turn c) 3) 4)) (update :turn #(mod (inc %) 3)))
                      c)]
              (recur (rest ids) (assoc carts id c) (assoc occupied p id)))))
        (recur (rest ids) carts occupied))
      {:carts carts})))

(defn solve
  ([source] (solve source true))
  ([source last?]
   (let [[tracks initial] (parse-track source)]
     (when (empty? initial) (throw (ex-info "No carts" {})))
     (loop [carts initial seen #{}]
       (cond
         (empty? carts) (throw (ex-info "No surviving cart" {}))
         (and last? (= 1 (count carts))) (str/join "," (position (first (vals carts))))
         (contains? seen carts) (throw (ex-info "No terminating collision" {}))
         :else (let [{:keys [crash] next-carts :carts} (tick tracks carts last?)]
                 (if crash (str/join "," crash) (recur next-carts (conj seen carts)))))))))

(def sample "/>-<\\\n|   |\n| /<+-\\\n| | | v\n\\>+</ |\n  |   ^\n  \\<->/")
(assert (= "2,0" (solve sample false)))
(assert (= "6,4" (solve sample)))
(assert (= "1,0" (solve "><" false)))
(assert (= "1,0" (solve ">><")))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
