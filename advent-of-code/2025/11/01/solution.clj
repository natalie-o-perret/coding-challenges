(require '[clojure.string :as str])

(defn solve
  ([source] (solve source false))
  ([source required]
   (let [graph (reduce (fn [graph line]
                         (let [[_ node outputs] (re-matches #"([a-z]+):\s*(.*)" line)
                               children (if (str/blank? outputs) [] (str/split outputs #"\s+"))]
                           (when (or (nil? node) (contains? graph node)
                                     (some #(not (re-matches #"[a-z]+" %)) children))
                             (throw (ex-info "invalid device" {})))
                           (assoc graph node children)))
                       {} (remove str/blank? (str/split-lines source)))
         memo (atom {})
         visiting (atom #{})]
     (letfn [(paths [node seen]
               (let [seen (bit-or seen (case node "dac" 1 "fft" 2 0))
                     state [node seen]]
                 (cond
                   (= node "out") (if (or (not required) (= seen 3)) 1N 0N)
                   (contains? @memo state) (get @memo state)
                   :else
                   (do
                     (when (contains? @visiting state)
                       (throw (ex-info "cyclic device graph" {})))
                     (swap! visiting conj state)
                     (let [total (reduce +' 0N (map #(paths % seen) (get graph node [])))]
                       (swap! visiting disj state)
                       (swap! memo assoc state total)
                       total)))))]
       (paths (if required "svr" "you") 0)))))

(assert (= 2 (solve "you: a b\na: out\nb: out\n")))
(assert (= 1 (solve "svr: dac\ndac: fft\nfft: out\n" true)))
(assert (= 1 (solve "svr: fft\nfft: dac\ndac: out\n" true)))
(assert (= 0 (solve "svr: fft\nfft: out\n" true)))
(println "Clojure:" (str (solve (slurp "../input.txt"))))
