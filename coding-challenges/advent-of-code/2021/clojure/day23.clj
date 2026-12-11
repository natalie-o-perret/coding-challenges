(ns aoc2021.day23 (:require [aoc2021.util :as u] [clojure.string :as str]))
(def doors [2 4 6 8])
(def stops [0 1 3 5 7 9 10])
(def energy {\A 1 \B 10 \C 100 \D 1000})
(defn target [c] (- (int c) (int \A)))
(defn clear? [hall a b] (every? #(= \. (hall %)) (range (+ a (compare b a)) (+ b (compare b a)) (compare b a))))
(defn moves [[hall rooms]]
  (let [ready (fn [r c] (and (some #{\.} r) (every? #{\. c} r)))
        depth (count (rooms 0))]
    (concat
     (for [i stops :let [c (hall i)] :when (not= c \.)
           :let [j (target c) room (rooms j) door (doors j)]
           :when (and (ready room c) (clear? hall i door))
           :let [d (last (keep-indexed (fn [d x] (when (= x \.) d)) room))]]
       [[(assoc hall i \.) (assoc-in rooms [j d] c)] (*' (energy c) (+ (abs (- i door)) d 1))])
     (mapcat
      (fn [j]
        (let [room (rooms j) top (first (keep-indexed (fn [d c] (when (not= c \.) d)) room))]
          (when (and top (not (every? #{(char (+ 65 j))} (subvec room top))))
            (let [c (room top) from (doors j) base (assoc-in rooms [j top] \.) dest (target c)]
              (concat
               (for [i stops :when (and (= \. (hall i)) (clear? hall from i))]
                 [[(assoc hall i c) base] (*' (energy c) (+ (inc top) (abs (- from i))))])
               (when (and (not= j dest) (ready (rooms dest) c) (clear? hall from (doors dest)))
                 (let [d (last (keep-indexed (fn [d x] (when (= x \.) d)) (rooms dest)))]
                   [[[hall (assoc-in base [dest d] c)] (*' (energy c) (+ top d 2 (abs (- from (doors dest)))))]])))))))
      (range 4)))))
(defn parse-state [s part]
  (let [ls (str/split-lines (str/trimr s))
        _ (when-not (and (>= (count ls) 4) (= "#############" (first ls))
                         (re-matches #"#[.A-D]{11}#" (second ls)) (= "  #########" (last ls))) (u/fail "Invalid burrow"))
        hall (vec (subs (second ls) 1 12))
        body (subvec (vec ls) 2 (dec (count ls)))
        _ (when-not (and (re-matches #"###[.A-D]#[.A-D]#[.A-D]#[.A-D]###" (first body))
                         (every? #(re-matches #"  #[.A-D]#[.A-D]#[.A-D]#[.A-D]#" %) (rest body))) (u/fail "Invalid rooms"))
        rows (mapv #(mapv (vec %) [3 5 7 9]) body)
        rows (if (and (= part 2) (= 2 (count rows))) (vec (concat [(first rows)] [(vec "DCBA") (vec "DBAC")] [(last rows)])) rows)
        rooms (apply mapv vector rows) depth (count rows)]
    (when-not (and (#{2 4} depth) (every? #(= \. (hall %)) doors)
                   (every? (fn [[j room]] (not-any? #{\.} (drop-while #{\.} room))) (map-indexed vector rooms))
                   (every? #(= depth (get (frequencies (concat hall (mapcat identity rooms))) % 0)) "ABCD")) (u/fail "Invalid amphipod population"))
    [hall rooms]))
(defn solve [s part]
  (u/dijkstra (parse-state s part)
              (fn [[hall rooms]] (and (every? #{\.} hall) (every? true? (map-indexed #(every? #{(char (+ 65 %1))} %2) rooms)))) moves))
(defn check []
  (let [solved "#############\n#...........#\n###A#B#C#D###\n  #A#B#C#D#\n  #########"]
    (assert (= 0 (solve solved 1))))
  (assert (clear? (vec "...........") 2 8)))
