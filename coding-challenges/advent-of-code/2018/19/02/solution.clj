(load-file "../../device.clj")
(defn solve [source] (device/solve source 19 2))
(device/self-test)
(println (str "Clojure: " (solve (slurp "../input.txt"))))
