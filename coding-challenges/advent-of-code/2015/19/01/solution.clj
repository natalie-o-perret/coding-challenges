(ns solution (:require [clojure.string :as str]))

(defn parse [text]
  (let [sections (str/split (str/replace (str/trim text) "\r\n" "\n") #"\n\n" -1)]
    (when (or (not= 2 (count sections)) (not (re-matches #"[A-Za-z0-9]+" (second sections))))
      (throw (ex-info "Expected rules, a blank line, and one molecule" {})))
    [(mapv (fn [line]
             (let [match (re-matches #"([A-Za-z0-9]+) => ([A-Za-z0-9]+)" line)]
               (when-not match (throw (ex-info "Invalid replacement rule" {})))
               (vec (rest match))))
           (str/split (first sections) #"\n" -1))
     (second sections)]))

(defn solve [text]
  (let [[rules target] (parse text)]
    (count (set (for [[left right] rules
                      i (range (inc (- (count target) (count left))))
                      :when (= left (subs target i (+ i (count left))))]
                  (str (subs target 0 i) right (subs target (+ i (count left)))))))))

(def sample "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n")
(assert (= 4 (solve (str sample "HOH"))))
(assert (= 7 (solve (str sample "HOHOHO"))))
(assert (= 1 (solve "H => OO\n\nH2O")))
(assert (= 2 (solve "e => He\nH => HO\n\nHOe")))
(assert (= 2 (solve "H => O\n\nHeH")))
(assert (= 2 (solve "AA => B\n\nAAA")))
(assert (= 1 (solve "H => H\nH => H\n\nHH")))
(doseq [invalid ["H => HO\nHOH" "H => H!\n\nH" "H => O\n\nH\nO" " => O\n\nH"]]
  (assert (try (parse invalid) false (catch Exception _ true))))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
