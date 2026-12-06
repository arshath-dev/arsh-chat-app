# Threat Model: Trusted Backend

## Overview
Arsh Chat App utilizes a **Trusted Backend** architecture. The app is **not** end-to-end encrypted. 

## Trust Boundaries
1. **Client**: Flutter applications running on iOS and Android. Assumed to be compromised if physical device access is obtained.
2. **Transport**: Data in transit is protected via HTTPS/TLS 1.2+.
3. **Backend**: Supabase (PostgreSQL, GoTrue Auth, Storage) is assumed to be a highly trusted environment.

## Explicit Assumptions & Accepted Risks
- **Message Content is Accessible to the Backend**: Trusted backend services, Edge Functions, and database administrators with privileged access can read message content.
- **Not End-to-End Encrypted**: RLS protects against unauthorized *client* access, not privileged backend access.
- **Local Database Extraction**: Cached local content in the Drift SQLite database may be readable after device compromise unless local OS-level or DB-level encryption is applied. 

## Mitigations
- **Row Level Security (RLS)**: Strictly enforced on the database layer to ensure clients can only read/write data they are authorized to access.
- **Supabase Infrastructure**: Data at rest is encrypted by Supabase underlying infrastructure (AWS/GCP).
- **TLS**: Prevents Man-in-the-Middle (MitM) attacks during data transit.
- **Suspension Enforcement**: `is_suspended` checks are hardcoded into RLS to immediately revoke access for malicious actors.
