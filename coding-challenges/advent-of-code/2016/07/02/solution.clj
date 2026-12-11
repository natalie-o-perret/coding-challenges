(require '[clojure.string :as str])

(defn solve [source part]

  (str (count (filter
               (fn [line]
                 (assert (re-matches #"[a-z]+(\[[a-z]+\][a-z]+)*" line))
                 (let [chunks (str/split line #"[\[\]]")
                       outside (take-nth 2 chunks) inside (take-nth 2 (rest chunks))
                       abba? (fn [s] (some (fn [[a b c d]] (and (= a d) (= b c) (not= a b))) (partition 4 1 s)))]
                   (if (= part 1) (and (some abba? outside) (not-any? abba? inside))
                       (some (fn [outer] (some (fn [[a b c]] (and (= a c) (not= a b) (some #(str/includes? % (str b a b)) inside))) (partition 3 1 outer))) outside))))
               (str/split-lines (str/trim source))))))

(assert (= (solve "abba[mnop]qrst\nabcd[bddb]xyyx\naaaa[qwer]tyui\nioxxoj[asdfgh]zxcvbn\naba[bab]xyz\nxyx[xyx]xyx\naaa[kek]eke\nzazbz[bzb]cdb" 2) (nth ["2" "3"] (dec 2))))
(println (str "Clojure: " (solve (slurp "../input.txt") 2)))
