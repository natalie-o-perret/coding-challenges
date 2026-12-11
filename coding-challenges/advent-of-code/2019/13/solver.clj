(load-file "../../intcode.clj")
(ns aoc2019.day13 (:require [aoc2019.intcode :as ic]))
(defn play [program free]
  (loop [vm (cond-> (ic/machine program) free (assoc-in [:memory 0] 2)) tiles {} pending [] score 0 ball 0 paddle 0]
    (let [[vm event value] (ic/run vm)]
      (case event
        :halted (do (assert (empty? pending) "Incomplete tile") [(count (filter #{2} (vals tiles))) score])
        :blocked (do (assert (and free (empty? pending)) "Unexpected joystick input") (recur (ic/enqueue vm [(compare ball paddle)]) tiles pending score ball paddle))
        :running (recur vm tiles pending score ball paddle)
        :output (let [pending (conj pending value)]
                  (if (< (count pending) 3) (recur vm tiles pending score ball paddle)
                      (let [[x y tile] pending]
                        (if (= [x y] [-1 0]) (recur vm tiles [] tile ball paddle)
                            (do (assert (and (<= 0 x) (<= 0 y) (<= 0 tile 4)) "Invalid tile")
                                (recur vm (assoc tiles [x y] tile) [] score (if (= tile 4) x ball) (if (= tile 3) x paddle)))))))))))
(defn solve [text part] (nth (play (ic/parse text) (= part 2)) (dec part)))
(defn self-test []
  (assert (= [0 0] (play [104 0 104 0 104 2 104 0 104 0 104 0 99] false)))
  (assert (= [0 1] (play [2 50 51 52 104 2 104 0 104 4 3 53 104 -1 104 0 4 53 99] true))))
