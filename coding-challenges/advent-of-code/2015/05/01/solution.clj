(ns solution
  (:require [clojure.java.io :as io]
            [clojure.string :as str]))

(defn is-nice? [s]
  (and (>= (count (filter #{\a \e \i \o \u} s)) 3)
       (boolean (some (fn [[a b]] (= a b)) (partition 2 1 s)))
       (not-any? #(str/includes? s %) ["ab" "cd" "pq" "xy"])))

(assert (is-nice? "ugknbfddgicrmopn"))
(assert (is-nice? "aaa"))
(assert (not (is-nice? "jchzalrnumimnmhp")))
(assert (not (is-nice? "haegwjzuvuyypxyu")))
(assert (not (is-nice? "dvszwmarrgswjxmb")))
(assert (not (is-nice? "")))
(assert (not (is-nice? "a")))
(assert (not (is-nice? "aa")))
(assert (not (is-nice? "aei")))
(assert (is-nice? "aeixx"))
(assert (not (is-nice? "aaab")))
(assert (not (is-nice? "aaacd")))
(assert (not (is-nice? "aaapq")))
(assert (not (is-nice? "aaaxy")))

(let [script-dir (.getParentFile (.getAbsoluteFile (io/file *file*)))
      input-path (io/file script-dir ".." "input.txt")
      strings (str/split-lines (slurp input-path))
      result (count (filter is-nice? strings))]
  (println (str "Clojure: " result)))
