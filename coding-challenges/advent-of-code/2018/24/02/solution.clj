(load-file "../battle.clj")
(defn solve [source] (battle/minimum-winning-boost (battle/parse source)))
(battle/check)
(println (str "Clojure: " (solve (slurp "../input.txt"))))
