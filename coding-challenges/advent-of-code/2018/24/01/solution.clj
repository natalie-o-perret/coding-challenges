(load-file "../battle.clj")
(defn solve [source]
  (let [[winner units] (battle/fight (battle/parse source) 0)]
    (when (neg? winner) (throw (ex-info "Stalemate has no winning army" {})))
    units))
(battle/check)
(println (str "Clojure: " (solve (slurp "../input.txt"))))
