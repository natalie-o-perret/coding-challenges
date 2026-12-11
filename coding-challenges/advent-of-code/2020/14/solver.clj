(ns solver (:require [clojure.string :as str]))
(defn volume [fixed] (bigint (bit-shift-left 1 (- 36 (Long/bitCount fixed)))))
(defn solve [source part]
  (let [{:keys [mask memory writes]}
        (reduce (fn [{:keys [mask] :as state} line]
                  (if-let [[_ mask] (re-matches #"mask = ([X01]{36})" line)] (assoc state :mask mask)
                          (let [[_ a v] (re-matches #"mem\[([0-9]+)\] = ([0-9]+)" line)]
                            (assert (and a mask) "Invalid docking instruction")
                            (let [address (Long/parseLong a) value (Long/parseLong v)
                                  bits (fn [pred] (reduce (fn [n c] (+ (* n 2) (if (pred c) 1 0))) 0 mask))
                                  ones (bits #{\1}) fixed (bits #(not= % \X)) keep (bits #(not= % \0))]
                              (assert (and (< address (bit-shift-left 1 36)) (< value (bit-shift-left 1 36))))
                              (if (= part 1) (assoc-in state [:memory address] (bit-or (bit-and value keep) ones))
                                  (update state :writes conj [fixed (bit-and (bit-or address ones) fixed) value]))))))
                {:memory {} :writes []} (str/split-lines (str/trim source)))]
    (assert mask "Missing mask")
    (if (= part 1) (reduce +' 0N (vals memory))
        (first (reduce (fn [[total covered] [fixed bits value]]
                         (let [[size updates] (reduce-kv (fn [[size updates] [f b] sign]
                                                           (if (not (zero? (bit-and (bit-xor bits b) fixed f))) [size updates]
                                                               (let [cube [(bit-or fixed f) (bit-or bits b)]]
                                                                 [(- size (* sign (volume (first cube)))) (update updates cube (fnil - 0N) sign)])))
                                                         [(volume fixed) {[fixed bits] 1N}] covered)
                               next (reduce-kv (fn [m cube sign] (let [n (+ (get m cube 0N) sign)] (if (zero? n) (dissoc m cube) (assoc m cube n)))) covered updates)]
                           [(+ total (* value size)) next])) [0N {}] (reverse writes))))))
(assert (= 165N (solve "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXX1XXXX0X\nmem[8] = 11\nmem[7] = 101\nmem[8] = 0" 1)))
(assert (= 208N (solve "mask = 000000000000000000000000000000X1001X\nmem[42] = 100\nmask = 00000000000000000000000000000000X0XX\nmem[26] = 1" 2)))
(assert (= 137438953472N (solve "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX\nmem[0] = 2" 2)))
