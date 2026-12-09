(require '[clojure.string :as str])
(defn solve [text target]
  (let [[rules initial] (reduce (fn [[rules initial] line]
                                  (if-let [[_ v b] (re-matches #"value (\d+) goes to bot (\d+)" (str/trim line))]
                                    [rules (conj initial [(parse-long b) (parse-long v)])]
                                    (let [[_ b lk li hk hi :as m] (re-matches #"bot (\d+) gives low to (bot|output) (\d+) and high to (bot|output) (\d+)" (str/trim line))]
                                      (assert (and m (not (contains? rules (parse-long b)))))
                                      [(assoc rules (parse-long b) [[lk (parse-long li)] [hk (parse-long hi)]]) initial]))) [{} []] (str/split-lines (str/trim text)))
        give (fn [[bots outputs queue] [[kind id] value]]
               (if (= kind "output")
                 (do (assert (not (contains? outputs id))) [bots (assoc outputs id value) queue])
                 (let [bots (update bots id (fnil conj []) value)]
                   [bots outputs (if (= 2 (count (bots id))) (conj queue id) queue)])))
        [bots outputs queue] (reduce give [{} {} clojure.lang.PersistentQueue/EMPTY] (map (fn [[b v]] [["bot" b] v]) initial))]
    (loop [bots bots outputs outputs queue queue compare -1]
      (if (empty? queue) [compare outputs]
          (let [id (peek queue) _ (assert (and (= 2 (count (bots id))) (contains? rules id)))
                [low high] (sort (bots id))
                compare (if (= [low high] target) id compare)
                [bots outputs queue] (reduce give [(assoc bots id []) outputs (pop queue)] (map vector (rules id) [low high]))]
            (recur bots outputs queue compare))))))
(def sample "value 5 goes to bot 2\nbot 2 gives low to bot 1 and high to bot 0\nvalue 3 goes to bot 1\nbot 1 gives low to output 1 and high to bot 0\nbot 0 gives low to output 2 and high to output 0\nvalue 2 goes to bot 2")
(let [[c o] (solve sample [2 5])] (assert (and (= c 2) (= 30 (* (o 0) (o 1) (o 2))))))
(let [[c o] (solve (slurp "../input.txt") [17 61]) part2 (= "02" (.getName (java.io.File. (System/getProperty "user.dir"))))]
  (assert (or part2 (<= 0 c)))
  (println "Clojure:" (if part2 (* (o 0) (o 1) (o 2)) c)))
