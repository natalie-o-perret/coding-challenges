(ns jigsaw
  (:require [clojure.string :as str]))

(defn rotate [grid]
  (mapv (fn [x] (apply str (map #(nth % x) (reverse grid)))) (range (count (first grid)))))

(defn orientations [grid]
  (mapcat #(take 4 (iterate rotate %)) [grid (mapv #(apply str (reverse %)) grid)]))

(defn arrange [source]
  (let [blocks (str/split (str/trim (str/replace source "\r\n" "\n")) #"\n\n")
        tiles (mapv (fn [block]
                      (let [[header & rows] (str/split-lines block)
                            [_ label] (re-matches #"Tile ([0-9]+):" header)
                            grid (vec rows)]
                        (when-not (and label (pos? (bigint label)))
                          (throw (ex-info "Invalid tile id" {})))
                        (when-not (and (>= (count grid) 3)
                                       (every? #(and (= (count %) (count grid)) (re-matches #"[.#]+" %)) grid))
                          (throw (ex-info "Tiles must be square . and # grids, at least 3" {})))
                        [(bigint label) grid])) blocks)
        width (long (Math/sqrt (count tiles)))
        _ (when-not (and (= (* width width) (count tiles))
                         (= (count tiles) (count (set (map first tiles))))
                         (apply = (map #(count (second %)) tiles)))
            (throw (ex-info "Expected equal tiles, distinct ids and square tile count" {})))
        all (vec (mapcat (fn [[tile [id grid]]]
                           (map (fn [image]
                                  {:tile tile :id id :grid image :top (first image) :bottom (last image)
                                   :left (apply str (map first image)) :right (apply str (map last image))})
                                (orientations grid))) (map-indexed vector tiles)))
        by-top (group-by :top all)
        by-left (group-by :left all)]
    (letfn [(search [placed used]
              (let [position (count placed)]
                (if (= position (count tiles))
                  placed
                  (let [top (when (>= position width) (:bottom (nth placed (- position width))))
                        left (when (pos? (mod position width)) (:right (peek placed)))
                        candidates (cond left (get by-left left) top (get by-top top) :else all)]
                    (some (fn [v]
                            (when (and (not (contains? used (:tile v))) (or (nil? top) (= top (:top v))))
                              (search (conj placed v) (conj used (:tile v))))) candidates)))))]
      (if-let [placed (search [] #{})]
        [placed width]
        (throw (ex-info "No complete tile arrangement" {}))))))

(def monster ["                  # " "#    ##    ##    ###" " #  #  #  #  #  #   "])
(def monster-offsets
  (vec (for [y (range 3) x (range 20) :when (= \# (nth (nth monster y) x))] [y x])))

(defn monster-cells [image]
  (reduce into #{}
          (for [y (range (- (count image) 2)) x (range (- (count (first image)) 19))
                :let [cells (mapv (fn [[dy dx]] [(+ y dy) (+ x dx)]) monster-offsets)]
                :when (every? (fn [[r c]] (= \# (nth (nth image r) c))) cells)] cells)))

(defn roughness [image]
  (- (count (filter #{\#} (apply str image)))
     (apply max (map #(count (monster-cells %)) (orientations image)))))

(defn solve [source part]
  (let [[placed width] (arrange source)]
    (case part
      1 (reduce *' 1 (map #(:id (nth placed %)) [0 (dec width) (- (count placed) width) (dec (count placed))]))
      2 (let [size (count (:grid (first placed)))
              image (vec (for [row (range width) y (range 1 (dec size))]
                           (apply str (for [column (range width)]
                                        (subs (nth (:grid (nth placed (+ (* row width) column))) y) 1 (dec size))))))]
          (roughness image))
      (throw (ex-info "Part must be 1 or 2" {})))))

(defn check []
  (let [tiny (str/join "\n\n" (map #(str "Tile " % ":\n...\n.#.\n...") (range 1 5)))
        cells (set (for [offset (range 2) [y x] monster-offsets] [y (+ x offset)]))
        image (mapv (fn [y] (apply str (for [x (range 21)] (if (cells [y x]) \# \.)))) (range 3))
        rectangle ["#.." ".##"]]
    (assert (= 24 (solve tiny 1)))
    (assert (= 4 (solve tiny 2)))
    (assert (= cells (monster-cells image)))
    (assert (zero? (roughness image)))
    (assert (= rectangle (nth (iterate rotate rectangle) 4)))))
