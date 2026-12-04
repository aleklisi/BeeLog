# Design

## Context

See `proposal.md` and `specs/apiary-public-page-and-directory/spec.md`. Public profiles are separate from private apiary data. Firebase Hosting already rewrites paths to the SPA, while the existing hash routes must continue to work. A profile is a public user-controlled surface, so rules and rendering safety are central.

## Goals / Non-Goals

**Goals:** Support one published profile per user, public profile and directory paths, safe profile content, and owner-controlled publication.

**Non-Goals:** Cloud Storage, geocoding, profile galleries, moderation workflows, or profiles per apiary.

## Decisions

- Store profiles at `publicProfiles/{slug}` and retain the current slug at `users/{uid}.publicProfileSlug`; update the pointer alongside slug changes and never overwrite another owner's document.
- Use a small pathname router for `/{slug}` and `/nasze-pasieki`, preserving hash routing. Let the hosting rewrite serve the SPA; no extra hosting redirect is needed.
- Permit public reads only for published documents; owners can manage their own draft. Omit email and private apiary data. Published profiles are intended to be indexable, but this change does not add a sitemap or custom robots policy.
- Render a limited Markdown subset and sanitize generated HTML; never allow raw HTML. Process photos in the browser to the specified dimensions/size and store only the compressed data URL.
- Query only published profiles, newest first, capped at 100. Load Leaflet only on the directory route; use OpenStreetMap tiles and only user-supplied coordinates, with no geocoding.
- A slug change creates the new profile and removes the old one only after collision checks and user confirmation. Do not create redirects. Show telephone links only when the owner supplied a number.
- Keep one image, no reporting action, and no marker clustering within this change; the 100-profile cap bounds the initial map workload.

## Risks / Trade-offs

- **Public details can be indexed or copied** → make publication explicit, provide preview and unpublish, and explain which fields are public.
- **Markdown or URL injection could expose visitors** → sanitize after rendering and validate link schemes; test hostile input.
- **Changing a slug breaks QR/NFC links** → warn before confirmation and make old-path behavior explicit.
- **Profile deletion depends on account-deletion flow** → add cleanup to the existing account-deletion path if available and keep manual profile deletion/unpublishing in Settings as the fallback.
