(require '[clojure.string :as str] '[clojure.set :as set])

(def required #{"byr" "iyr" "eyr" "hgt" "hcl" "ecl" "pid"})

(defn year? [s lo hi]
  (and (re-matches #"[0-9]{4}" s) (<= lo (parse-long s) hi)))

(defn valid? [p]
  (let [h (re-matches #"([0-9]+)(cm|in)" (p "hgt"))]
    (and (year? (p "byr") 1920 2002) (year? (p "iyr") 2010 2020) (year? (p "eyr") 2020 2030)
         h (if (= "cm" (nth h 2)) (<= 150 (bigint (nth h 1)) 193) (<= 59 (bigint (nth h 1)) 76))
         (re-matches #"#[0-9a-f]{6}" (p "hcl"))
         (#{"amb" "blu" "brn" "gry" "grn" "hzl" "oth"} (p "ecl"))
         (re-matches #"[0-9]{9}" (p "pid")))))

(defn solve [text part]
  (let [passports
        (for [block (str/split (str/trim (str/replace text "\r\n" "\n")) #"\n\s*\n")]
          (reduce (fn [p token]
                    (let [[k v :as kv] (str/split token #":" -1)]
                      (assert (and (= 2 (count kv)) (seq v) ((conj required "cid") k) (not (contains? p k))) "invalid or duplicate field")
                      (assoc p k v)))
                  {} (remove empty? (str/split block #"\s+"))))]
    (count (filter (fn [p] (and (set/subset? required (set (keys p))) (or (= part 1) (valid? p)))) passports))))
