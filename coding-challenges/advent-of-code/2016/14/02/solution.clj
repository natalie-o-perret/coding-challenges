(load-file "../../common/md5.clj")
(require '[clojure.string :as str])
(defn solve [source rounds needed]
  (let [salt (str/trim source)
        _ (assert (and (seq salt) (pos? rounds) (pos? needed)))
        digest (fn [index]
                 (let [value (loop [r rounds s (str salt index)] (if (zero? r) s (recur (dec r) (aoc2016.md5/hex-md5 s))))
                       runs (partition-by identity value)
                       triple (first (for [r runs :when (>= (count r) 3)] (first r)))
                       quints (set (for [r runs :when (>= (count r) 5)] (first r)))] [triple quints]))
        window (object-array (map digest (range 1001)))
        counts (atom (frequencies (mapcat second (rest (seq window)))))]
    (loop [i 0 found 0]
      (let [[triple _] (aget window (mod i 1001))
            found (if (pos? (get @counts triple 0)) (inc found) found)]
        (if (= found needed) i
            (do
              (doseq [c (second (aget window (mod (inc i) 1001)))] (swap! counts update c dec))
              (let [value (digest (+ i 1001))]
                (aset window (mod i 1001) value)
                (doseq [c (second value)] (swap! counts update c (fnil inc 0))))
              (recur (inc i) found)))))))
(assert (= 39 (solve "abc" 1 1)))
(assert (= 10 (solve "abc" 2017 1)))
(println "Clojure:" (solve (slurp "../input.txt") (if (= "02" (.getName (java.io.File. (System/getProperty "user.dir")))) 2017 1) 64))
