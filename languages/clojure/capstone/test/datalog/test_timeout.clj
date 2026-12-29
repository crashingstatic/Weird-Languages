(ns datalog.test-timeout
  "Fails a test that never finishes, so one infinite loop can't hang the run.
   A copy of the course helper, because the capstone is its own project:

       (use-fixtures :each (timeout-after 10000))"
  (:require [clojure.test :as t]))

(defn timeout-after
  "Returns an :each fixture that fails a test still running after `ms`.

   The JVM can't kill a thread that is stuck in a loop, so the stuck test is left
   behind, and anything it reports later is ignored."
  [ms]
  (fn [run-test]
    (let [report     t/report
          test-var   (atom nil)
          abandoned? (atom false)
          running    (binding [t/report (fn [m]
                                          (when-not @abandoned?
                                            (when (= :begin-test-var (:type m))
                                              (reset! test-var (:var m)))
                                            (report m)))]
                       (future (run-test)))]
      (when (= ::timeout (deref running ms ::timeout))
        (reset! abandoned? true)
        ;; Report a failure rather than throw: clojure.test doesn't catch
        ;; exceptions from fixtures, so throwing here would end the whole run.
        (binding [t/*testing-vars* (list @test-var)]
          (t/do-report (merge (select-keys (meta @test-var) [:file :line])
                              {:type     :fail
                               :message  "Never finished. Look for a loop that doesn't advance, or code waiting for something that never happens."
                               :expected (list 'finishes-within ms 'ms)
                               :actual   'still-running})))))))
