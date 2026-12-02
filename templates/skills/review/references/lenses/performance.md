# Performance lens

For changes on hot paths, loops over user data, I/O, rendering, startup, or with a performance requirement.

- Growth with input size: nested loops, N+1 queries or requests, repeated parsing or allocation per item or keystroke.
- Unbounded growth: caches, queues, listeners, or history that never shrink.
- Blocking work on the interface thread or event loop.
- Missing pagination, limits, or cancellation on operations over volume.
- Chatty I/O where one batched call would do.

Measure when feasible (benchmark, profile, or timing before and after at a realistic size). Otherwise state the input size where the problem appears and the operation count. No micro-optimizations and no finding without a realistic workload; severity follows the regression against the baseline or the spec's budget.
