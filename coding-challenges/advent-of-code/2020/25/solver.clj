(require '[clojure.string :as str])

(defn solve [source _part]
  (let [words (str/split (str/trim source) #"\s+")]
    (when (or (not= 2 (count words)) (not-every? #(re-matches #"[0-9]+" %) words)) (throw (ex-info "Expected two public keys" {})))
    (let [[card door :as keys] (mapv #(Long/parseLong %) words)]
      (when-not (every? #(< 0 % 20201227) keys) (throw (ex-info "Public key out of range" {})))
      (loop [value 1 encryption 1 steps 0]
        (cond
          (= value card) (str encryption)
          (= steps 20201227) (throw (ex-info "Public key outside subject subgroup" {}))
          :else (recur (mod (* value 7) 20201227) (mod (* encryption door) 20201227) (inc steps)))))))
(defn check-self []
  (assert (= "14897079" (solve "5764801\n17807724" 1)))
  (assert (= "1" (solve "1\n7" 1)))
  (assert (= "49" (solve "7\n49" 1))))
