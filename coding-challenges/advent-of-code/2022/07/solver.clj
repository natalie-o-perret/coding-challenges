(require '[clojure.string :as str])
(defn solve [s part]
  (let [[_ files] (reduce (fn [[path files] line]
                            (cond
                              (= line "$ cd /") [[] files]
                              (= line "$ cd ..") [(vec (butlast path)) files]
                              (str/starts-with? line "$ cd ") (let [path (conj path (subs line 5))] [path (assoc files (conj path "") 0)])
                              (str/starts-with? line "dir ") [path (assoc files (conj path (subs line 4) "") 0)]
                              (re-matches #"\d+ .*" line) (let [[size name] (str/split line #" " 2)] [path (assoc files (conj path name) (parse-long size))])
                              :else [path files])) [[] {[""] 0}] (str/split-lines s))
        sizes (reduce-kv (fn [m path size] (reduce #(update %1 (subvec path 0 %2) (fnil + 0) size) m (range (count path)))) {} files)]
    (if (= part 1) (reduce + (filter #(<= % 100000) (vals sizes)))
        (apply min (filter #(>= % (- (get sizes [] 0) 40000000)) (vals sizes))))))
