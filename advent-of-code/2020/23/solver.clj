(require '[clojure.string :as str])

(defn cups [source total moves]
  (let [text (str/trim source)]
    (when-not (re-matches #"[1-9]+" text) (throw (ex-info "Invalid cup labels" {})))
    (let [labels (mapv #(- (int %) (int \0)) text)
          n (count labels)
          ^ints links (int-array (inc total))]
      (when (or (< n 4) (not= (sort labels) (range 1 (inc n))) (< total n) (neg? moves))
        (throw (ex-info "Labels must permute 1 through cup count" {})))
      (doseq [[a b] (partition 2 1 (concat labels (range (inc n) (inc total)) [(first labels)]))] (aset-int links a b))
      (loop [current (long (first labels)) remaining (long moves)]
        (when (pos? remaining)
          (let [a (aget links current) b (aget links a) c (aget links b)
                destination (loop [d (if (= current 1) total (dec current))]
                              (if (or (= d a) (= d b) (= d c)) (recur (if (= d 1) total (dec d))) d))]
            (aset-int links current (aget links c))
            (aset-int links c (aget links destination))
            (aset-int links destination a)
            (recur (long (aget links current)) (dec remaining)))))
      links)))

(defn solve [source part]
  (if (= part 2)
    (let [^ints links (cups source 1000000 10000000) a (aget links 1)] (str (*' a (aget links a))))
    (let [^ints links (cups source (count (str/trim source)) 100)]
      (loop [label (aget links 1) answer ""]
        (if (= label 1) answer (recur (aget links label) (str answer label)))))))

(defn check-self []
  (let [^ints links (cups "389125467" 9 10)] (assert (= 9 (aget links 1))) (assert (= 2 (aget links 9))))
  (assert (= "67384529" (solve "389125467" 1)))
  (assert (= 2 (aget ^ints (cups "1234" 4 1) 1))))
