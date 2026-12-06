# Local Cache Security

## Overview
To improve user experience and support basic offline viewing, the Flutter application caches message data locally using the `drift` package (SQLite).

## Security Assumptions
- The application relies on the host OS application-sandbox protection (iOS Data Protection and Android App Sandbox) to secure the SQLite database.
- **Drift is not inherently encrypted.** Local database extraction (e.g., via a compromised device, rooted/jailbroken device) can reveal cached messages.

## Data Segregation & Cleanup
To minimize exposure:
- **User Isolation**: A separate local database is created for each authenticated user (e.g., `arsh_db_{userId}.sqlite`). This prevents cross-account cache exposure if a single device is shared.
- **Aggressive Cleanup**: The `DataCleanupService` guarantees that upon intentional logout or session revocation, the local `.sqlite`, `-wal`, and `-shm` files are explicitly deleted. All cached images, videos, thumbnails, and temp files are wiped.
