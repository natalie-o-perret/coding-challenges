(ns solution
  (:require [clojure.data.json :as json]
            [clojure.string :as str]))

(defn total [value]
  (cond
    (integer? value) value
    (number? value) (throw (ex-info "Expected a JSON integer" {:value value}))
    (map? value) (if (some #{"red"} (vals value)) 0 (reduce +' 0 (map total (vals value))))
    (vector? value) (reduce +' 0 (map total value))
    :else 0))

(defn solve [source]
  (total (json/read-str (str/trim source) :bigdec true :extra-data-fn json/on-extra-throw)))

(assert (= 8 (solve "{\"a\":[1,{\"b\":\"red\",\"c\":2},3],\"d\":4}")))
(assert (= 3 (solve "[-1,{\"2\":\"3\",\"x\":4},true,null]")))
(assert (= 6 (solve "[\"red\",1,5]")))
(assert (= 5 (solve "{\"red\":5,\"a\":\"6\"}")))
(assert (= 0 (solve "{\"x\":\"r\\u0065d\",\"n\":9}")))
(assert (= 3 (solve "{\"a\":{\"x\":\"red\",\"n\":2},\"n\":3}")))
(assert (= -7 (solve "-7")))
(assert (= 0 (solve "[]")))
(assert (try (solve "[1.5]") false (catch clojure.lang.ExceptionInfo _ true)))
(assert (try (solve "{}{}") false (catch clojure.lang.ExceptionInfo _ true)))

(println (str "Clojure: " (solve (slurp "../input.txt"))))
