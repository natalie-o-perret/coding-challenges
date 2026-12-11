(load-file "../../intcode.clj")
(ns solution
  (:require [aoc2019.intcode :as ic]
            [clojure.string :as str]))

(defn password [text] (second (re-find #"typing (\d+) on the keypad" text)))

(defn section [text heading]
  (->> (str/split-lines text)
       (drop-while #(not= heading %)) rest
       (take-while #(str/starts-with? % "- "))
       (mapv #(subs % 2))))

(defn room [text]
  (let [names (re-seq #"(?m)^== (.+) ==$" text)
        name (second (last names))]
    (when-not name (throw (ex-info "missing room description" {})))
    (let [tail (subs text (.lastIndexOf text (str "== " name " ==")))]
      {:name name :doors (section tail "Doors here lead:") :items (section tail "Items here:")})))

(defn exchange
  ([vm] (exchange vm nil))
  ([vm command]
   (loop [vm (if command (ic/enqueue vm (map int (str command "\n"))) vm) output []]
     ;; shortcut: bounded trials reject non-terminating traps, raise limits for larger adventures
     (if (>= (count output) 100000) [vm (apply str output) :running]
         (let [[next state value] (ic/run-limited vm 1000000)]
           (if (= state :output)
             (do (when-not (<= 0 value 127) (throw (ex-info "non-ASCII adventure output" {})))
                 (recur next (conj output (char value))))
             [next (apply str output) state]))))))

(defn safe-item? [snapshot item]
  (let [[trial _ take-state] (exchange snapshot (str "take " item))]
    (and (= take-state :blocked)
         (let [[trial inventory state] (exchange trial "inv")]
           (and (= state :blocked)
                (some #{item} (section inventory "Items in your inventory:"))
                (let [[trial _ drop-state] (exchange trial (str "drop " item))]
                  (and (= drop-state :blocked)
                       (let [[_ inventory state] (exchange trial "inv")]
                         (and (= state :blocked)
                              (not-any? #{item} (section inventory "Items in your inventory:")))))))))))

(defn route [graph start target]
  (loop [queue (conj clojure.lang.PersistentQueue/EMPTY [start []]) seen #{start}]
    (when (empty? queue) (throw (ex-info "disconnected adventure map" {})))
    (let [[current path] (peek queue)]
      (if (= current target) path
          (let [next (remove (fn [[_ room]] (seen room)) (get graph current))]
            (recur (into (pop queue) (map (fn [[direction room]] [room (conj path direction)]) next))
                   (into seen (map second next))))))))

(defn explore [initial opening]
  (let [first (:name (room opening))]
    (loop [queue (conj clojure.lang.PersistentQueue/EMPTY first)
           snapshots {first initial} descriptions {first opening}
           graph {first {}} items [] checkpoint nil]
      (if (empty? queue) {:graph graph :items items :checkpoint checkpoint :first first}
          (let [current (peek queue) info (room (descriptions current))
                items (into items (map #(vector current %) (filter #(safe-item? (snapshots current) %) (:items info))))
                state (reduce
                       (fn [{:keys [queue snapshots descriptions graph] :as state} direction]
                         (if (:code state) (reduced state)
                             (do
                               (when-not (#{"north" "south" "east" "west"} direction)
                                 (throw (ex-info "unknown adventure direction" {})))
                               (let [[trial reply status] (exchange (snapshots current) direction)]
                                 (if-let [code (password reply)] (reduced (assoc state :code code))
                                         (do
                                           (when-not (= status :blocked) (throw (ex-info "movement did not return to a prompt" {})))
                                           (if (str/includes? reply "Alert!") (assoc state :checkpoint [current direction])
                                               (let [destination (:name (room reply))
                                                     state (assoc-in state [:graph current direction] destination)]
                                                 (if (contains? snapshots destination) state
                                                     (-> state
                                                         (update :queue conj destination)
                                                         (assoc-in [:snapshots destination] trial)
                                                         (assoc-in [:descriptions destination] reply)
                                                         (assoc-in [:graph destination] {})))))))))))
                       {:queue (pop queue) :snapshots snapshots :descriptions descriptions :graph graph :checkpoint checkpoint}
                       (:doors info))]
            (if-let [code (:code state)] {:code code}
                    (recur (:queue state) (:snapshots state) (:descriptions state) (:graph state) items (:checkpoint state))))))))

(defn travel [vm graph start target]
  (let [[vm current] (reduce (fn [[vm _] direction]
                               (let [[vm text state] (exchange vm direction)]
                                 (when-not (= state :blocked) (throw (ex-info "failed to follow explored route" {})))
                                 [vm (:name (room text))]))
                             [vm start] (route graph start target))]
    (when-not (= current target) (throw (ex-info "route reached the wrong room" {})))
    [vm current]))

(defn subsets [vm held direction]
  (if (empty? held) (password (second (exchange vm direction)))
      (let [[without _ state] (exchange vm (str "drop " (first held)))]
        (when-not (= state :blocked) (throw (ex-info "could not prepare inventory subset" {})))
        (or (subsets without (rest held) direction) (subsets vm (rest held) direction)))))

(defn solve [source]
  (let [[initial opening state] (exchange (ic/machine (ic/parse source)))]
    (or (password opening)
        (do
          (when-not (= state :blocked) (throw (ex-info "adventure did not request a command" {})))
          (let [{:keys [code graph items checkpoint first]} (explore initial opening)]
            (or code
                (do
                  (when-not checkpoint (throw (ex-info "pressure floor not found" {})))
                  (let [[vm current] (reduce (fn [[vm current] [location item]]
                                               (let [[vm _] (travel vm graph current location)
                                                     [vm _ state] (exchange vm (str "take " item))]
                                                 (when-not (= state :blocked) (throw (ex-info "could not collect safe item" {})))
                                                 [vm location]))
                                             [initial first] items)
                        [vm _] (travel vm graph current (checkpoint 0))
                        [vm inventory state] (exchange vm "inv")
                        held (section inventory "Items in your inventory:")]
                    (when-not (and (= state :blocked) (= (set held) (set (map second items))))
                      (throw (ex-info "inventory mismatch" {})))
                    (or (subsets vm held (checkpoint 1))
                        (throw (ex-info "no inventory subset passed the pressure floor" {})))))))))))

(ic/self-test)
(assert (= "98765" (password "typing 98765 on the keypad")))
(assert (nil? (password "Room 42")))
(assert (= "Dock" (:name (room "== Old ==\n\n== Dock ==\nDoors here lead:\n- east\n\nItems here:\n- coin\n"))))
(assert (= :running (last (exchange (ic/machine [1105 1 0])))))
(println (str "Clojure: " (solve (slurp "../input.txt"))))
