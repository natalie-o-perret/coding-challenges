(load-file "../../device.clj")
(defn solve [source] (device/solve source 21 2))
(device/self-test)
(println (str "Clojure: " (solve (slurp "../input.txt"))))
