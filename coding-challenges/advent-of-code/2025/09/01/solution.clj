(load-file "../solver.clj")
(movie-theater/self-test)
(println "Clojure:" (movie-theater/solve (slurp "../input.txt") false))
