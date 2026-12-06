# Logging and Redaction

## Redaction Policy
The Arsh Chat App implements a strict centralized redaction policy (`AppLogger`) to prevent sensitive data from leaking into debug consoles, HTTP intercepts, or crash reporting systems (e.g., Crashlytics, Sentry).

## Target Data
The following data MUST NOT be logged:
- Message text, Story text, and Report evidence.
- JWT Access and Refresh tokens.
- OTPs.
- Phone numbers and raw contact lists.
- Signed URLs and Push Tokens (FCM/APNs).
- Service-Role keys.

## Implementation Details
- In development mode, `AppLogger` uses regex filters to redact emails, phone numbers, and JWT tokens before passing them to `debugPrint()`.
- The `supabase_flutter` SDK is configured to suppress verbose logging in production to prevent underlying HTTP transport logs from leaking headers and payloads.
- Identifiers (e.g., User IDs, Conversation IDs) may be logged for tracing but should be hashed or truncated if used in external analytics.
