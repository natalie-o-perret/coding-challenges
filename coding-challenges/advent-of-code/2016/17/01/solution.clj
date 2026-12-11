(load-file "../../common/md5.clj")
(require '[clojure.string :as str])
(defn solve [code longest]
  (when-not (and (seq code) (not (re-find #"\s" code))) (throw (ex-info "Invalid passcode" {})))
  (loop [q (conj clojure.lang.PersistentQueue/EMPTY [0 0 ""]) best nil]
    (if (empty? q) (or best (throw (ex-info "No route to vault" {})))
        (let [[x y path] (peek q) q (pop q)]
          (if (and (= x 3) (= y 3))
            (if longest (recur q (str (count path))) path)
            (let [hash (aoc2016.md5/hex-md5 (str code path))
                  next (for [[i [dx dy c]] (map-indexed vector [[0 -1 "U"] [0 1 "D"] [-1 0 "L"] [1 0 "R"]])
                             :let [xx (+ x dx) yy (+ y dy)]
                             :when (and (<= (int \b) (int (nth hash i)) (int \f)) (<= 0 xx 3) (<= 0 yy 3))]
                         [xx yy (str path c)])]
              (recur (into q next) best)))))))
(assert (= "DDRRRD" (solve "ihgpwlah" false)))
(assert (= "370" (solve "ihgpwlah" true)))
(println (str "Clojure: " (solve (str/trim (slurp "../input.txt")) false)))
