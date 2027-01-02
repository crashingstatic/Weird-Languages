(ns datalog.unify
  "Milestone 2 — Pattern matching with logic variables.

   A logic variable (lvar) is a symbol whose name starts with '?'. A
   pattern is shaped like a fact but its slots may be lvars or literals.
   `match` compares a pattern with a fact, and gives a map from lvars to
   values, or nil if they don't fit. A variable that occurs twice must
   get the same value both times, and `{}` isn't `nil`. `substitute` puts
   the values back into a pattern.")

(defn lvar?
  "True iff `x` is a logic variable: a symbol whose name starts with '?'."
  [_x]
  (throw (ex-info "not implemented" {:milestone 2})))

(defn match
  "Compare `pattern` with `fact`. Returns a bindings map on success,
   nil on failure. The 3-arg form starts with bindings that already
   hold, and returns those as well."
  ([_pattern _fact]
   (throw (ex-info "not implemented" {:milestone 2})))
  ([_bindings _pattern _fact]
   (throw (ex-info "not implemented" {:milestone 2}))))

(defn substitute
  "Walk `pattern` and replace any lvar that appears in `bindings` with
   its bound value. Lvars not in bindings are left as-is."
  [_bindings _pattern]
  (throw (ex-info "not implemented" {:milestone 2})))
