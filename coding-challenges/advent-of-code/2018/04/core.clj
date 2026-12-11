(ns guards (:require [clojure.string :as str]))
(def sample "[1518-11-03 00:09] wakes up\n[1518-11-01 00:00] Guard #10 begins shift\n[1518-11-01 00:05] falls asleep\n[1518-11-01 00:07] wakes up\n[1518-11-02 00:00] Guard #99 begins shift\n[1518-11-02 00:08] falls asleep\n[1518-11-02 00:09] wakes up\n[1518-11-03 00:00] Guard #99 begins shift\n[1518-11-03 00:08] falls asleep")
(defn solve [source part]
  (let [events (sort-by first (map (fn [line]
                                     (let [[_ stamp event] (re-matches #"\[([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2})\] (.+)" (str/trim line))]
                                       (assert stamp "Invalid event")
                                       (let [time (java.time.LocalDateTime/parse (str/replace stamp " " "T"))]
                                         (assert (pos? (.getYear time)) "Invalid year")
                                         [time event])))
                                   (remove str/blank? (str/split-lines source))))
        _ (assert (and (seq events) (= (count events) (count (distinct (map first events))))))
        [counts _ asleep]
        (reduce (fn [[counts guard asleep] [time event]]
                  (if-let [[_ id] (re-matches #"Guard #([0-9]+) begins shift" event)]
                    (let [id (parse-long id)]
                      (assert (and (nil? asleep) id (<= 1 id 1000000000)))
                      [(if (contains? counts id) counts (assoc counts id (vec (repeat 60 0)))) id nil])
                    (case event
                      "falls asleep" (do (assert (and guard (nil? asleep) (zero? (.getHour time)))) [counts guard time])
                      "wakes up" (do (assert (and asleep (zero? (.getHour time)) (= (.toLocalDate time) (.toLocalDate asleep))))
                                     [(reduce #(update-in %1 [guard %2] inc) counts (range (.getMinute asleep) (.getMinute time))) guard nil])
                      (throw (ex-info "Invalid event" {})))))
                [{} nil nil] events)]
    (assert (nil? asleep) "Unfinished sleep")
    (if (= part 1)
      (let [[g minutes] (first (sort-by (fn [[g ms]] [(- (reduce + ms)) g]) counts))
            m (first (sort-by (fn [m] [(- (minutes m)) m]) (range 60)))] (* g m))
      (let [[_ g m] (first (sort (for [[g ms] counts m (range 60)] [(- (ms m)) g m])))] (* g m)))))
