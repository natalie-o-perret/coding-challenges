(require '[clojure.string :as str])

(load-file "../../common/md5.clj")
(defn password [door part zeros size]
  (let [prefix (apply str (repeat zeros \0))]
    (loop [index 0 output (vec (repeat size nil)) filled 0]
      (if (= filled size) (apply str output)
          (let [h (aoc2016.md5/hex-md5 (str door index))
                p (if (= part 1) filled (- (int (nth h zeros)) (int \0)))
                accept (and (str/starts-with? h prefix) (<= 0 p) (< p size) (nil? (output p)))]
            (recur (inc index) (if accept (assoc output p (nth h (if (= part 1) zeros (inc zeros)))) output) (if accept (inc filled) filled)))))))

(defn solve [source part]

  (let [door (str/trim source)]
    (assert (and (seq door) (not (re-find #"\s" door))))
    (password door part 5 8)))

(assert (and (= "89" (password "abc" 1 1 2)) (= "30" (password "abc" 2 1 2))))
(println (str "Clojure: " (solve (slurp "../input.txt") 2)))
