(ns puzzle (:require [clojure.string :as str]))

(defn decode [text width height part]
  (let [text (str/trim text) size (* width height)]
    (when-not (and (re-matches #"[0-9]+" text) (zero? (mod (count text) size))) (throw (ex-info "invalid image" {})))
    (let [layers (mapv vec (partition size text))]
      (if (= part 1)
        (let [layer (apply min-key #(count (filter #{\0} %)) (reverse layers)) counts (frequencies layer)]
          (str (* (get counts \1 0) (get counts \2 0))))
        (->> (range size)
             (map (fn [i] (case (or (first (remove #{\2} (map #(nth % i) layers))) \2) \1 \# \0 \space \2 \space (throw (ex-info "invalid visible pixel" {})))))
             (partition width) (map #(apply str %)) (str/join "\n"))))))
(defn solve [text part] (decode text 25 6 part))
(defn check [] (and (= "1" (decode "123456789012" 3 2 1)) (= " #\n# " (decode "0222112222120000" 2 2 2))))
