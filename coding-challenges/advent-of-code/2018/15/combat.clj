(ns combat (:require [clojure.string :as str]))

(defn parse-map [source]
  (let [rows (mapv #(str/replace % #"\r$" "") (str/split (str/trim source) #"\n"))
        w (count (first rows))]
    (when (or (< (count rows) 3) (< w 3)
              (some #(or (not= w (count %)) (some (complement #{\# \. \E \G}) %)) rows))
      (throw (ex-info "Invalid map" {})))
    (when (or (some #(not= \# %) (concat (first rows) (last rows)))
              (some #(or (not= \# (first %)) (not= \# (last %))) rows))
      (throw (ex-info "Map must be enclosed" {})))
    (let [grid (apply str rows)
          units (vec (keep-indexed (fn [p c] (when (#{\E \G} c) [p c 200])) grid))]
      (when (empty? units) (throw (ex-info "No units" {})))
      [w grid units])))

(defn neighbours [p w] [(- p w) (dec p) (inc p) (+ p w)])

(defn move-unit [units i enemies w grid]
  (let [pos (get-in units [i 0])
        occupied (set (keep-indexed (fn [j [p _ hp]] (when (and (not= i j) (pos? hp)) p)) units))
        targets (set (filter #(and (not= \# (nth grid %)) (not (occupied %)))
                             (mapcat #(neighbours (get-in units [% 0]) w) enemies)))
        distance (int-array (count grid) -1)
        first-step (int-array (count grid))
        queue (java.util.ArrayDeque.)]
    (aset-int distance pos 0)
    (.add queue pos)
    (while (not (.isEmpty queue))
      (let [p (int (.remove queue))]
        (doseq [n (neighbours p w)]
          (when (and (not= \# (nth grid n)) (not (occupied n)) (neg? (aget distance n)))
            (aset-int distance n (inc (aget distance p)))
            (aset-int first-step n (if (zero? (aget distance p)) n (aget first-step p)))
            (.add queue n)))))
    (if-let [target (first (sort-by #(vector (aget distance %) %) (filter #(not (neg? (aget distance %))) targets)))]
      (assoc-in units [i 0] (aget first-step target))
      units)))

(defn play-round [units w grid power protect rounds]
  (loop [units units order (sort-by #(get-in units [% 0]) (range (count units)))]
    (if-let [i (first order)]
      (if (not (pos? (get-in units [i 2])))
        (recur units (rest order))
        (let [enemies (filterv #(and (pos? (get-in units [% 2])) (not= (get-in units [i 1]) (get-in units [% 1]))) (range (count units)))
              adjacent (fn [us] (filter #(some #{(get-in us [% 0])} (neighbours (get-in us [i 0]) w)) enemies))]
          (if (empty? enemies)
            [:done (*' rounds (reduce +' (map #(max 0 (nth % 2)) units)))]
            (let [units (if (seq (adjacent units)) units (move-unit units i enemies w grid))
                  victim (first (sort-by #(vector (get-in units [% 2]) (get-in units [% 0])) (adjacent units)))
                  units (if (nil? victim) units (update-in units [victim 2] - (if (= \E (get-in units [i 1])) power 3)))]
              (if (and protect (some? victim) (= \E (get-in units [victim 1])) (not (pos? (get-in units [victim 2]))))
                [:done nil]
                (recur units (rest order)))))))
      [:round units])))

(defn battle [source power protect]
  (let [[w grid units] (parse-map source)]
    (loop [units units rounds 0 seen #{}]
      (let [state (mapv #(vector (nth % 0) (nth % 2)) units)]
        (when-not (seen state)
          (let [[kind value] (play-round units w grid power protect rounds)]
            (if (= kind :done) value
                (recur value (inc rounds) (conj seen state)))))))))

(defn solve [source part2]
  (if-not part2
    (or (battle source 3 false) (throw (ex-info "Stalemate" {})))
    (do
      (when-not (some #(= \E (nth % 1)) (nth (parse-map source) 2)) (throw (ex-info "No elves" {})))
      ;; Above 200 every elf attack already kills in one hit.
      (or (some #(battle source % true) (range 3 201))
          (throw (ex-info "No casualty-free elf victory (stalemate or unavoidable death)" {}))))))

(defn check []
  (let [sample "#######\n#.G...#\n#...EG#\n#.#.#G#\n#..G#E#\n#.....#\n#######"]
    (assert (= 27730 (solve sample false)))
    (assert (= 4988 (solve sample true)))
    (assert (= 134 (solve "#####\n#EG.#\n#####" false)))
    (assert (= 134 (solve "#####\n#EG.#\n#####" true)))
    (assert (nil? (battle "#####\n#E#G#\n#####" 3 false)))))
