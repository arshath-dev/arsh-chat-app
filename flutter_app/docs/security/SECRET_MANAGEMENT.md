# Secret Management

## API Keys
- The `SUPABASE_URL` and `SUPABASE_ANON_KEY` are public-safe keys required for the Flutter client to initialize the Supabase SDK. They are not considered highly sensitive secrets but should be managed via `.env` files and obfuscated in CI/CD pipelines.
- **Never** expose the `SUPABASE_SERVICE_ROLE_KEY` in the Flutter application.

## Environment Variables
- Environment variables are loaded dynamically based on the current build flavor (`dev`, `staging`, `prod`) using the `--dart-define` mechanism or `flutter_dotenv`.

## Developer Guidelines
- Do not hardcode secrets into the repository.
- Ensure `.env` is listed in `.gitignore`.
- Edge Functions handling privileged operations must use the Service Role key injected securely via Supabase Secrets manager.
