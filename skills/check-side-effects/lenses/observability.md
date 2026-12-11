# Observability lens: failures nobody would see

A change that fails in production should leave a trace someone reads. Flag only what the diff adds or changes, and judge it against how the repo already reports errors (its error tracker, its logger): a failure reported the repo's way is fine.

## 1. A failure goes silent

- A new outside call (HTTP, email, payment, LLM, storage) whose error is caught and replaced with a default, an empty result or a success, with nothing reported.
- A background job, scheduled task, queue consumer or webhook handler whose failure reaches no one: no error report, no failed status, no bounded retry.
- A new error path that answers the caller with success (a 200, an empty list) while the work did not happen.

Losing or corrupting data without a trace is a `blocker`; any other silent failure is `should-fix`.

## 2. The report can't be acted on

- An error reported without what it takes to find the case: the record's id, the outside call and its status, the job or request it ran in.
- An error reported on every request of a busy path, where one failure would flood the tracker and bury the rest.

## 3. The report leaks

A secret, a token, or personal data (an email, an address, payment details) written into a log line or an error report. That is a `blocker`.
