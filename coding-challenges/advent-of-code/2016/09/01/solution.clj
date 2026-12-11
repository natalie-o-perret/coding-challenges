(require '[clojure.string :as str])
(defn solve [source recursive]
  (let [text (str/replace source #"\s" "")]
    (letfn [(length [start end]
              (loop [i start total 0]
                (if (= i end) total
                    (if (not= \( (.charAt text i))
                      (recur (inc i) (inc total))
                      (let [close (.indexOf text ")" i)
                            _ (assert (and (>= close i) (< close end)))
                            fields (str/split (subs text (inc i) close) #"x")
                            _ (assert (= 2 (count fields)))
                            [size times] (map parse-long fields)
                            next (+ close 1 size)]
                        (assert (and (<= 0 size) (<= 0 times) (<= next end)))
                        (recur next (+ total (* times (if recursive (length (inc close) next) size)))))))))]
      (length 0 (count text)))))
(assert (= 18 (solve "X(8x2)(3x3)ABCY" false)))
(assert (= 20 (solve "X(8x2)(3x3)ABCY" true)))
(println "Clojure:" (solve (slurp "../input.txt") (= "02" (.getName (java.io.File. (System/getProperty "user.dir"))))))
