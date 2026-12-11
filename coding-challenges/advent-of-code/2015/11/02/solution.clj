(ns solution
  (:require [clojure.string :as str]))

(defn has-two-pairs? [password]
  (loop [letters (seq password) pairs #{}]
    (if (< (count letters) 2)
      (>= (count pairs) 2)
      (if (= (first letters) (second letters))
        (recur (drop 2 letters) (conj pairs (first letters)))
        (recur (next letters) pairs)))))

(defn valid? [password]
  (and (not-any? #{\i \o \l} password)
       (some (fn [[a b c]] (= (inc (int a)) (int b) (dec (int c))))
             (partition 3 1 password))
       (has-two-pairs? password)))

(defn increment [password]
  (let [letters (loop [letters (vec password) i 7]
                  (when (neg? i) (throw (ex-info "No next eight-letter password" {})))
                  (if (= (letters i) \z)
                    (recur (assoc letters i \a) (dec i))
                    (assoc letters i (char (inc (int (letters i)))))))
        forbidden (first (keep-indexed (fn [i c] (when (#{\i \o \l} c) i)) letters))]
    (apply str (if forbidden
                 (concat (subvec letters 0 forbidden)
                         [(char (inc (int (letters forbidden))))]
                         (repeat (- 7 forbidden) \a))
                 letters))))

(defn next-password [password]
  (when-not (re-matches #"[a-z]{8}" password)
    (throw (ex-info "Expected eight lowercase ASCII letters" {})))
  (loop [candidate (increment password)]
    (if (valid? candidate) candidate (recur (increment candidate)))))

(assert (not (has-two-pairs? "aaaa")))
(assert (not (valid? "abcaaaaa")))
(assert (not (valid? "hijklmmn")))
(assert (= "abcdffaa" (next-password "abcdefgh")))
(assert (= "abcdffbb" (next-password "abcdffaa")))
(assert (= "ghjaabcc" (next-password "ghijklmn")))

(println (str "Clojure: " (next-password (next-password (str/trim (slurp "../input.txt"))))))
