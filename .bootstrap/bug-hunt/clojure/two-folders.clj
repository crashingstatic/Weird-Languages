;; A user may be logged in twice, and both connections share the current folder. The macro evaluates its
;; argument twice: once for the check, and once for the use. Each request alone works as it should.
;; Run: clojure -Srepro -M two-folders.clj
(defn public? [path] (.startsWith ^String path "shelf/"))
(defmacro when-public [path then]
  `(if (public? ~path) (~then ~path) :no))

(def folder (atom "shelf/"))
(defn cd [to] (reset! folder to))
(defn fetch [file] (when-public (str @folder file) (fn [path] [:here-is path])))

(println "ordinary:" (fetch "map.txt"))
(cd "private/")
(println "refused: " (fetch "wages.txt"))

;; One connection changes the folder all the time, and the other one asks for the file all the time.
(def done (atom false))
(def other (future (while (not @done) (cd "shelf/") (cd "private/"))))
(let [tries 100000
      leaks (count (filter #{[:here-is "private/wages.txt"]} (doall (repeatedly tries #(fetch "wages.txt")))))]
  (reset! done true)
  (println "attack:  " leaks "leaks in" tries "tries"))
(shutdown-agents)
