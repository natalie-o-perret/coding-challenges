(require '[clojure.string :as str])
(defn words [s] (re-seq #"\S+" s))
(defn solve [source part]
  (str (count (filter (fn [line] (let [ws (map #(if (= part 1) % (sort %)) (words line))] (= (count ws) (count (set ws))))) (str/split-lines source)))))
(assert (= "3" (solve "abc bca\nfoo bar\nx x\nabc cab bca" 1)))
(assert (= "3" (solve "aa bb cc dd ee\naa bb cc dd aa\naa bb cc dd aaa\nabc bca" 1)))
(println "Clojure:" (solve (slurp "../input.txt") 1))
