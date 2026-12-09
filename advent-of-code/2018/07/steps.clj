(ns steps (:require [clojure.string :as str] [clojure.set :as set]))

(defn solve [source workers base]
  (when (or (< workers 1) (neg? base)) (throw (ex-info "Invalid worker configuration" {})))
  (let [edges (reduce (fn [edges line]
                        (let [[_ a b] (re-matches #"Step ([A-Z]) must be finished before step ([A-Z]) can begin\." line)]
                          (when-not a (throw (ex-info "Invalid dependency" {})))
                          (-> edges (update a #(or % #{})) (update b (fnil conj #{}) a))))
                      (sorted-map) (str/split-lines source))]
    (loop [done #{} active (sorted-map) order "" time 0N]
      (if (= (count done) (count edges)) [order time]
          (let [ready (filter (fn [[n deps]] (and (not (done n)) (not (contains? active n)) (set/subset? deps done))) edges)
                active (reduce (fn [a [n _]] (assoc a n (+' time base (inc (- (int (first n)) (int \A)))))) active (take (- workers (count active)) ready))]
            (when (empty? active) (throw (ex-info "Dependency cycle" {})))
            (let [next-time (apply min (vals active)) finished (map first (filter #(= next-time (second %)) active))]
              (recur (into done finished) (apply dissoc active finished) (apply str order finished) next-time)))))))

(defn checks []
  (let [sample (str/join "\n" (map #(str "Step " (first %) " must be finished before step " (second %) " can begin.") ["CA" "CF" "AB" "AD" "BE" "DE" "FE"]))]
    (assert (= "CABDFE" (first (solve sample 1 0))))
    (assert (= 15 (second (solve sample 2 0)))))
  (assert (= 10 (second (solve "Step A must be finished before step D can begin.\nStep B must be finished before step C can begin.\nStep D must be finished before step E can begin.\nStep C must be finished before step E can begin." 2 0))))
  (assert (try (solve "Step A must be finished before step A can begin." 1 0) false (catch clojure.lang.ExceptionInfo _ true))))
