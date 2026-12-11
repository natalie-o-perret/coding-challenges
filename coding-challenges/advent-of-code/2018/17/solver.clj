(require '[clojure.string :as str])
(defn solve [source]
  (let [clay (set (mapcat (fn [line]
                            (let [[_ a fs b ls hs] (re-matches #"([xy])=(\d+), ([xy])=(\d+)\.\.(\d+)" line)]
                              (when (or (nil? a) (= a b)) (throw (ex-info "Invalid vein" {})))
                              (let [f (parse-long fs) lo (parse-long ls) hi (parse-long hs)]
                                (when (> lo hi) (throw (ex-info "Reversed vein" {})))
                                (for [n (range lo (inc hi))] (if (= a "x") [f n] [n f]))))) (str/split-lines (str/trim source))))
        ymin (apply min (map second clay)) ymax (apply max (map second clay)) flowing (atom #{}) settled (atom #{})]
    (letfn [(blocked [x y] (or (clay [x y]) (@settled [x y])))
            (frame [x y] {:x x :y y :phase 0 :n x :left x :lc false :rc false})]
      (loop [frames [(frame 500 0)] result false]
        (when (seq frames)
          (let [{:keys [x y phase n left lc rc] :as f} (peek frames)
                replace-top (fn [f] (conj (pop frames) f))]
            (case phase
              0 (if (or (> y ymax) (blocked x y))
                  (recur (pop frames) (<= y ymax))
                  (do (swap! flowing conj [x y])
                      (recur (conj (replace-top (assoc f :phase 1)) (frame x (inc y))) false)))
              1 (if result (recur (replace-top (assoc f :phase 2)) result) (recur (pop frames) false))
              (2 4) (let [direction (if (= phase 2) -1 1)]
                      (if (clay [(+ n direction) y])
                        (if (= phase 2)
                          (recur (replace-top (assoc f :left n :lc true :n x :phase 4)) result)
                          (recur (replace-top (assoc f :rc true :phase 6)) result))
                        (let [n (+ n direction)]
                          (swap! flowing conj [n y])
                          (recur (conj (replace-top (assoc f :phase (inc phase) :n n)) (frame n (inc y))) false))))
              (3 5) (cond result (recur (replace-top (assoc f :phase (dec phase))) result)
                          (= phase 3) (recur (replace-top (assoc f :left n :lc false :n x :phase 4)) false)
                          :else (recur (replace-top (assoc f :rc false :phase 6)) false))
              6 (let [closed (and lc rc)]
                  (when closed (swap! settled into (for [i (range left (inc n))] [i y])))
                  (recur (pop frames) closed))))))
      (mapv (fn [cells] (count (filter (fn [[_ y]] (<= ymin y ymax)) cells))) [@flowing @settled]))))
(defn check []
  (assert (= [4 0] (solve "x=498, y=1..2\nx=501, y=1..3\ny=3, x=500..501")))
  (assert (= [57 29] (solve "x=495, y=2..7\ny=7, x=495..501\nx=501, y=3..7\nx=498, y=2..4\nx=506, y=1..2\nx=498, y=10..13\nx=504, y=10..13\ny=13, x=498..504")))
  (assert (= [2 0] (solve "y=2, x=499..501")))
  (assert (= [8 2] (solve "x=499, y=1..3\nx=501, y=1..3\ny=3, x=499..501"))))
