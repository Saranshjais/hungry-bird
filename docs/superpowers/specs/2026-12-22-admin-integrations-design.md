# Integration credentials in the admin panel

**Why:** the owner sets up Razorpay and email from the admin panel, without touching Render.

**Behaviour**
- App Settings > Configuration has Razorpay and SMTP forms, editable by super admins only. Other staff see status only.
- Secrets (key secret, webhook secret, SMTP password) are masked while typing and never returned by the API. They can only be replaced or removed.
- A test button checks the saved Razorpay keys; another sends a test email to the signed-in admin.
- Changes apply immediately. Render values keep working until an integration is saved in the panel.
- Push stays status-only: the mobile app does not register for push.

**Storage:** each integration is one encrypted row (Fernet, key derived from SECRET_KEY). Changing SECRET_KEY means
entering credentials again. SECRET_KEY and DATABASE_URL stay on Render.

**Approaches:** encrypted in the database (chosen); plain text in the database (a leak exposes the keys);
writing to Render through its API (needs a Render token and a restart per change).

**Non-goals:** push delivery, other providers, moving SECRET_KEY / DATABASE_URL.
