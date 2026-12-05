# AI-readable diagnostics logs

The Android app writes three small UTF-8 plain-text files into its private app storage directory at files/diagnostics/. Other apps cannot read this directory by default.

## Files

| File | Purpose | Retention |
|---|---|---|
| session.txt | Latest app session header: app/build identity, Android version, device model/manufacturer/ABI and UTC start time. | Replaced at each app launch. |
| events.txt | Chronological lifecycle and user-visible diagnostic actions. | Appends; bounded to approximately 256 KiB. |
| errors.txt | Exceptions, error names, messages and stack traces. | Appends; bounded to approximately 256 KiB. |

The in-app Diagnostics & logs menu can share one combined text report or export each original file separately using Android's document picker. Nothing is uploaded automatically. Sharing is always user-initiated.

## Record format

- Encoding: UTF-8.
- Time: ISO-8601 UTC (TIME_UTC=...Z).
- Event/error records: one metadata line with stable TYPE and NAME fields followed by key=value fields.
- Newlines and backslashes inside field values are escaped as \\n, \\r and \\\\.
- Error records include MESSAGE, STACK_TRACE_BEGIN, stack trace lines and STACK_TRACE_END.
- session.txt uses one KEY=value field per line.
- FORMAT_VERSION=1 identifies this schema. Keep field names stable; add fields rather than renaming existing ones.

Example event (one line):

    TIME_UTC=2026-12-05T12:34:56Z TYPE=EVENT NAME=APP_RESUMED

Example error:

    TIME_UTC=2026-12-05T12:35:02Z TYPE=ERROR NAME=UNCAUGHT_EXCEPTION thread=main exception=java.lang.IllegalStateException
    MESSAGE=Example failure
    STACK_TRACE_BEGIN
    java.lang.IllegalStateException: Example failure
      at com.example.Component.run(Component.kt:42)
    STACK_TRACE_END

## AI triage instructions

When these files are supplied to an AI assistant:

1. Read session.txt first to establish app/device/build context.
2. Read errors.txt and identify the first relevant exception and its complete stack trace.
3. Correlate its UTC timestamp with nearby entries in events.txt.
4. Separate confirmed facts from hypotheses. Do not infer a root cause from the final stack-trace frame alone.
5. Report the likely failing component, evidence, confidence, smallest safe fix and a regression test.
6. Preserve exact exception names, messages, file paths and line numbers when available.
7. If the logs show truncation, request a fresh reproduction/export rather than assuming missing events never occurred.

## Privacy and limits

The logger intentionally avoids GPS/location, account identifiers, advertising IDs, contacts and unrelated personal data. Device model and Android version are included because they materially affect compatibility. Logs remain app-private until exported/shared by the user. Retention is bounded; older records can be removed when the cap is reached. A crash log can contain application data embedded in an exception message, so review before sharing publicly.
