(ns aoc2021.day22 (:require [aoc2021.util :as u]))
(defn intersection [a b]
  (let [pairs (mapv (fn [[lo hi] [other-lo other-hi]] [(max lo other-lo) (min hi other-hi)]) a b)]
    (when (every? (fn [[lo hi]] (<= lo hi)) pairs) pairs)))
(defn solve [s part]
  (let [terms (reduce (fn [terms line]
                        (let [[_ state] (re-matches #"(on|off) x=-?\d+\.\.-?\d+,y=-?\d+\.\.-?\d+,z=-?\d+\.\.-?\d+" line)
                              _ (when-not state (u/fail "Invalid reboot step"))
                              box (mapv vec (partition 2 (u/ints line)))
                              _ (when-not (every? (fn [[a b]] (<= a b)) box) (u/fail "Reversed cuboid"))
                              box (if (= part 1) (intersection box [[-50 50] [-50 50] [-50 50]]) box)]
                          (if-not box terms
                                  (let [changes (reduce-kv (fn [m other sign]
                                                             (if-let [overlap (intersection box other)] (update m overlap (fnil -' 0N) sign) m)) {} terms)
                                        changes (if (= state "on") (update changes box (fnil +' 0N) 1) changes)]
                                    (into {} (remove (comp zero? val) (merge-with +' terms changes))))))) {} (u/lines s))]
    (reduce-kv (fn [n box sign] (+' n (*' sign (reduce *' (map (fn [[a b]] (inc (- b a))) box))))) 0N terms)))
(defn check []
  (assert (= 39 (solve "on x=10..12,y=10..12,z=10..12\non x=11..13,y=11..13,z=11..13\noff x=9..11,y=9..11,z=9..11\non x=10..10,y=10..10,z=10..10" 2)))
  (assert (= 1 (solve "on x=-51..-50,y=0..0,z=0..0" 1))))
