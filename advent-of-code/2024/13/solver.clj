(require '[clojure.string :as str])
(defn egcd [a b] (if (zero? b) [a 1N 0N] (let [[g x y] (egcd b (mod a b))] [g y (- x (* (quot a b) y))])))
(defn floor-div [a b] (let [q (quot a b)] (if (neg? (rem a b)) (dec q) q)))
(defn cost [[ax ay bx by px py] limit]
  (let [valid (fn [a b] (and (>= a 0) (>= b 0) (or (nil? limit) (and (<= a limit) (<= b limit)))))
        det (- (* ax by) (* ay bx))]
    (if (not (zero? det))
      (let [na (- (* px by) (* py bx)) nb (- (* ax py) (* ay px))]
        (if (and (zero? (rem na det)) (zero? (rem nb det)) (valid (quot na det) (quot nb det))) (+ (* 3 (quot na det)) (quot nb det)) 0))
      (if (or (not= (* ax py) (* ay px)) (not= (* bx py) (* by px))) 0
          (let [[u v t] (if (or (pos? ax) (pos? bx)) [ax bx px] [ay by py])]
            (cond
              (and (zero? u) (zero? v)) 0
              (zero? u) (if (and (zero? (rem t v)) (valid 0 (quot t v))) (quot t v) 0)
              (zero? v) (if (and (zero? (rem t u)) (valid (quot t u) 0)) (* 3 (quot t u)) 0)
              :else (let [[g x y] (egcd u v)]
                      (if (not (zero? (rem t g))) 0
                          (let [a (* x (quot t g)) b (* y (quot t g)) da (quot v g) db (quot u g)
                                lo (if limit (max (- (floor-div a da)) (- (floor-div (- limit b) db))) (- (floor-div a da)))
                                hi (if limit (min (floor-div b db) (floor-div (- limit a) da)) (floor-div b db))
                                k (if (>= (* 3 da) db) lo hi)]
                            (if (> lo hi) 0 (+ (* 3 (+ a (* k da))) (- b (* k db)))))))))))))
(defn solve [source shifted]
  (reduce +' 0 (for [block (str/split (str/trim (str/replace source "\r\n" "\n")) #"\n\n")]
                 (let [m (re-matches #"Button A: X\+(\d+), Y\+(\d+)\s+Button B: X\+(\d+), Y\+(\d+)\s+Prize: X=(\d+), Y=(\d+)" block)]
                   (assert m)
                   (let [[ax ay bx by px py] (map bigint (rest m)) offset (if shifted 10000000000000N 0)]
                     (cost [ax ay bx by (+ px offset) (+ py offset)] (when-not shifted 100)))))))
(assert (= 280 (cost [94N 34N 22N 67N 8400N 5400N] 100)))
(assert (= 4 (cost [2N 2N 1N 1N 4N 4N] nil)))
(assert (= 2 (cost [1N 1N 4N 4N 8N 8N] nil)))
(assert (= 7 (cost [0N 2N 0N 3N 0N 7N] nil)))
