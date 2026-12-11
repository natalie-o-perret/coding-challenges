(require '[clojure.string :as str])

(defn solve [source part]

  (let [rooms (keep (fn [line]
                      (let [[_ name sector checksum] (re-matches #"([a-z-]+)-([0-9]+)\[([a-z]{5})\]" line)
                            _ (assert name "invalid room")
                            id (Long/parseLong sector)
                            expected (->> name (remove #{\-}) frequencies (sort-by (fn [[c n]] [(- n) c])) (take 5) (map first) (apply str))]
                        (when (= expected checksum)
                          [id (apply str (map (fn [c] (if (= c \-) \space (char (+ (int \a) (mod (+ (- (int c) (int \a)) id) 26))))) name))]))) (str/split-lines (str/trim source)))]
    (str (if (= part 1) (reduce + (map first rooms))
             (or (some (fn [[id name]] (when (= name "northpole object storage") id)) rooms) (throw (ex-info "northpole room missing" {})))))))

(assert (= (solve "aaaaa-bbb-z-y-x-123[abxyz]\na-b-c-d-e-f-g-h-987[abcde]\nnot-a-real-room-404[oarel]\ntotally-real-room-200[decoy]\nmnqsgonkd-naidbs-rsnqzfd-1[ndsqa]" 2) (nth ["1515" "1"] (dec 2))))
(println (str "Clojure: " (solve (slurp "../input.txt") 2)))
