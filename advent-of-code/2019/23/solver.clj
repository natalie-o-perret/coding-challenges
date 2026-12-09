(load-file "../../intcode.clj")
(require '[aoc2019.intcode :as ic])

(defn network [program part2 size]
  (when (<= size 0) (throw (ex-info "Empty network" {})))
  (loop [machines (mapv #(ic/enqueue (ic/machine program) [%]) (range size)) buffers (vec (repeat size [])) nat nil last-y nil]
    (let [[machines buffers nat activity answer]
          (reduce (fn [[machines buffers nat activity answer :as acc] i]
                    (if (some? answer) (reduced acc)
                        (loop [machines machines buffers buffers nat nat activity (or activity (seq (:input (machines i)))) fed-idle false]
                          (let [[vm state value] (ic/run (machines i)) machines (assoc machines i vm)]
                            (case state
                              :output (let [buffer (conj (buffers i) value)]
                                        (if (= 3 (count buffer))
                                          (let [[target x y] buffer buffers (assoc buffers i [])]
                                            (cond
                                              (= target 255) (if part2 (recur machines buffers [x y] true fed-idle) [machines buffers nat true y])
                                              (<= 0 target (dec size)) (recur (update machines (int target) ic/enqueue [x y]) buffers nat true fed-idle)
                                              :else (throw (ex-info "Invalid packet address" {}))))
                                          (recur machines (assoc buffers i buffer) nat true fed-idle)))
                              :blocked (if fed-idle [machines buffers nat activity nil]
                                           (recur (update machines i ic/enqueue [-1]) buffers nat activity true))
                              :running (recur machines buffers nat activity fed-idle)
                              :halted (throw (ex-info "NIC halted" {})))))))
                  [machines buffers nat false nil] (range size))]
      (if (some? answer) answer
          (if (and (not activity) (every? #(empty? (:input %)) machines) (every? empty? buffers) (some? nat))
            (let [[x y] nat]
              (if (= y last-y) y (recur (update machines 0 ic/enqueue [x y]) buffers nat y)))
            (recur machines buffers nat last-y))))))

(defn answer [text part2] (network (ic/parse text) part2 50))
(defn checks []
  (ic/self-test)
  (let [p (ic/parse "3,100,104,255,4,100,4,100,3,101,1008,101,-1,102,1005,102,8,3,103,104,255,1001,101,1,101,4,101,4,103,1105,1,8")]
    (assert (= 0 (network p false 2)))
    (assert (= 1 (network p true 2)))
    (assert (= 0 (network p true 1)))))
