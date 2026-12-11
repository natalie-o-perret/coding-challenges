(ns aoc2016.md5
  (:import [java.security MessageDigest]
           [java.nio.charset StandardCharsets]
           [java.util HexFormat]))

(defn hex-md5 [^String text]
  (.formatHex (HexFormat/of)
              (.digest (MessageDigest/getInstance "MD5")
                       (.getBytes text StandardCharsets/UTF_8))))
