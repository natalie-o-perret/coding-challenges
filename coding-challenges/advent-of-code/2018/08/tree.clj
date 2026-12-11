(ns tree (:require [clojure.string :as str]))

(defn solve [source]
  (let [data (mapv (fn [token] (when-not (re-matches #"[0-9]+" token) (throw (ex-info "Invalid integer" {}))) (bigint token))
                   (re-seq #"\S+" source))
        header (fn [index] (when (> (+ index 2) (count data)) (throw (ex-info "Truncated header" {})))
                 {:children (data index) :metadata (data (inc index)) :values []})]
    (loop [index 2 stack [(header 0)] total 0N value 0N]
      (if (empty? stack)
        (do (when (not= index (count data)) (throw (ex-info "Trailing data" {}))) [total value])
        (let [{:keys [children metadata values]} (peek stack)]
          (if (pos? children)
            (recur (+ index 2) (conj (conj (pop stack) (assoc (peek stack) :children (dec children))) (header index)) total value)
            (do
              (when (> metadata (- (count data) index)) (throw (ex-info "Truncated metadata" {})))
              (let [end (+ index (int metadata)) entries (subvec data index end)
                    value (reduce +' 0N (if (empty? values) entries (map #(if (<= 1 % (count values)) (values (dec (int %))) 0N) entries)))
                    parents (pop stack)
                    stack (if (empty? parents) parents (conj (pop parents) (update (peek parents) :values conj value)))]
                (recur end stack (reduce +' total entries) value)))))))))

(defn checks []
  (assert (= [138 66] (solve "2 3 0 3 10 11 12 1 1 0 1 99 2 1 1 2")))
  (assert (= [10 7] (solve "1 3 0 1 7 0 1 2")))
  (doseq [source ["" "0" "0 1" "0 0 1" "-1 0" "0 -1"]]
    (assert (try (solve source) false (catch clojure.lang.ExceptionInfo _ true)))))
