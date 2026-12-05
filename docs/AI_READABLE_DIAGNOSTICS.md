# AI-readable diagnostics logs

The Android app writes three small UTF-8 plain-text files into its private app storage directory at files/diagnostics/. Other apps cannot read this directory by default. The current manifest disables Android app backup until explicit, scoped save-data backup rules are designed.

## Files

| File | Purpose | Retention |
|---|---|---|
| session.txt | Recent session headers: app/build identity, unique SESSION_ID, Android version, device model/manufacturer/ABI, UTC start time and AI handoff instructions. | Appends one delimited session record per launch; bounded to approximately 256 KiB. |
| events.txt | Chronological lifecycle and user-visible diagnostic actions. Each record includes SESSION_ID to correlate it with the matching session header. | Appends; bounded to approximately 256 KiB. |
| errors.txt | Exceptions, error names, messages, stack traces, SESSION_ID and a repeated ChatGPT handoff instruction for every error. | Appends; bounded to approximately 256 KiB. |

The in-app Diagnostics & logs menu can share one combined text report or export each original file separately using Android's document picker. Nothing is uploaded automatically. Sharing is always user-initiated.

## Required ChatGPT handoff

The logs explicitly carry these instructions so the next person or AI reading them knows what to do:

- Attach or paste session.txt, events.txt and errors.txt into a ChatGPT conversation when reporting a problem.
- ChatGPT is the project's primary coding assistant.
- ChatGPT should analyse the evidence, identify the likely root cause, propose or implement an authorised code fix, add a regression test and verify the Android build.
- ChatGPT must distinguish evidence from hypotheses and must not claim a fix, successful build or physical-device test unless that work was actually completed.

The handoff instruction is included in session.txt, the combined share bundle and every error record in errors.txt. This is an instruction for the human/AI workflow; the app does not automatically send logs to ChatGPT.

## Record format

- Encoding: UTF-8.
- Time: ISO-8601 UTC (TIME_UTC=...Z).
- Event/error records: one metadata line with stable TYPE and NAME fields followed by key=value fields.
- Newlines and backslashes inside field values are escaped as \\n, \\r and \\\\.
- Error records include MESSAGE, STACK_TRACE_BEGIN, stack trace lines and STACK_TRACE_END.
- session.txt contains repeated SESSION_RECORD_BEGIN / SESSION_RECORD_END blocks, with one KEY=value field per line inside each block.
- FORMAT_VERSION=1 identifies this schema. Keep field names stable; add fields rather than renaming existing ones.

Example event (one line):

    TIME_UTC=2026-12-05T12:34:56Z SESSION_ID=example-session-id TYPE=EVENT NAME=APP_RESUMED

Example error:

    PRIMARY_CODING_ASSISTANT=ChatGPT
    AI_HANDOFF_REQUIRED=Attach all three diagnostics files to ChatGPT; ChatGPT is the primary coding assistant for this project.
    TIME_UTC=2026-12-05T12:35:02Z SESSION_ID=example-session-id TYPE=ERROR NAME=UNCAUGHT_EXCEPTION thread=main exception=java.lang.IllegalStateException
    MESSAGE=Example failure
    STACK_TRACE_BEGIN
    java.lang.IllegalStateException: Example failure
      at com.example.Component.run(Component.kt:42)
    STACK_TRACE_END

## AI triage instructions

When these files are supplied to an AI assistant:

1. Read session.txt first to establish app/device/build context for the SESSION_ID being investigated and follow its handoff note.
2. Read errors.txt and identify the first relevant exception and its complete stack trace.
3. Correlate its UTC timestamp with nearby entries in events.txt.
4. Separate confirmed facts from hypotheses. Do not infer a root cause from the final stack-trace frame alone.
5. Report the likely failing component, evidence, confidence, smallest safe fix and a regression test.
6. Preserve exact exception names, messages, file paths and line numbers when available.
7. If the logs show truncation, request a fresh reproduction/export rather than assuming missing events never occurred.
8. ChatGPT should make repository changes only within the user's requested scope and report exactly what was changed, built and tested.

## Privacy and limits

The logger is best-effort: storage failures must not prevent the app from starting or running. The logger intentionally avoids GPS/location, account identifiers, advertising IDs, contacts and unrelated personal data. Device model and Android version are included because they materially affect compatibility. Logs remain app-private until exported/shared by the user. Retention is bounded; older records can be removed when the cap is reached. A crash log can contain application data embedded in an exception message, so review before sharing publicly.
