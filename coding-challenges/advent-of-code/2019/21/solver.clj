(load-file "../../intcode.clj")
(require '[aoc2019.intcode :as ic] '[clojure.string :as str])

(defn instructions [run]
  (vec (concat (mapcat (fn [[i c]] (concat [["NOT" c (if (zero? i) \J \T)]] (when (pos? i) [["OR" \T \J]]))) (map-indexed vector "ABC"))
               [["AND" \D \J]] (when run [["NOT" \E \T] ["NOT" \T \T] ["OR" \H \T] ["AND" \T \J]]))))

(defn validate [code run]
  (assert (<= (count code) 15))
  (doseq [mask (range 512)]
    (let [registers (into {\T false \J false} (map-indexed #(vector %2 (bit-test mask %1)) "ABCDEFGHI"))
          expected (and (registers \D) (not (every? registers "ABC")) (or (not run) (registers \E) (registers \H)))
          result (reduce (fn [r [op s t]] (assoc r t (case op "NOT" (not (r s)) "AND" (and (r s) (r t)) "OR" (or (r s) (r t))))) registers code)]
      (assert (= expected (result \J))))))

(defn script [run]
  (let [code (instructions run)] (validate code run)
       (str (apply str (map #(str (str/join " " %) "\n") code)) (if run "RUN\n" "WALK\n"))))

(defn answer [text part2]
  (let [outputs (ic/execute (ic/parse text) (map int (script part2)))]
    (when (or (empty? outputs) (<= (peek outputs) 255)) (throw (ex-info "Springdroid did not report hull damage" {})))
    (peek outputs)))

(defn checks []
  (ic/self-test)
  (validate (instructions false) false) (validate (instructions true) true)
  (assert (= 334 (answer "3,0,1001,0,256,0,4,0,99" false)))
  (assert (= 334 (answer "3,0,1001,0,256,0,4,0,99" true))))
