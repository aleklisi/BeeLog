# Design

## Context

See `proposal.md`, `specs/apiary-public-page-and-directory/spec.md`, and `specs/settings-and-user/spec.md`. Public profiles are separate from private apiary data. Firebase Hosting already rewrites paths to the SPA, while the existing hash routes must continue to work. A profile is a public user-controlled surface, so rules and rendering safety are central. Profile management lives in a dedicated collapsible settings section alongside the existing settings sections.

## Goals / Non-Goals

**Goals:** Support one published profile per user, public profile and directory paths, safe profile content, owner-controlled publication, and a collapsible public-profile settings section with slug guidance.

**Non-Goals:** Cloud Storage, geocoding, profile location or a directory map, profile galleries, moderation workflows, or profiles per apiary.

## Decisions

- Store profiles at `publicProfiles/{slug}` and retain the current slug at `users/{uid}.publicProfileSlug`; update the pointer alongside slug changes and never overwrite another owner's document.
- Use a small pathname router for `/{slug}` and `/nasze-pasieki`, preserving hash routing. Let the hosting rewrite serve the SPA; no extra hosting redirect is needed.
- Permit public reads only for published documents; owners can manage their own draft. Omit email and private apiary data. Published profiles are intended to be indexable, but this change does not add a sitemap or custom robots policy.
- Render a limited Markdown subset and sanitize generated HTML; never allow raw HTML. Process photos in the browser to the specified dimensions/size and store only the compressed data URL.
- Query only published profiles, newest first, capped at 100. Render the directory as a list without Leaflet, map tiles, markers, geocoding, or stored coordinates.
- A slug change creates the new profile and removes the old one only after collision checks and user confirmation. Do not create redirects. Show telephone links only when the owner supplied a number.
- Keep one image and no reporting action within this change. Keep the directory list capped at 100 profiles.
- Render the public-profile settings as the first collapsible settings section, expanded by default, with its own toggle and `aria-expanded` state. Show short slug guidance under the slug input in Polish and English.
- Remove latitude, longitude, and `location` from the model, settings form, public profile decoder, Firestore document shape, and directory UI; keep `addressText` as the only location-related public field.

## Risks / Trade-offs

- **Public details can be indexed or copied** → make publication explicit, provide preview and unpublish, and explain which fields are public.
- **Markdown or URL injection could expose visitors** → sanitize after rendering and validate link schemes; test hostile input.
- **Changing a slug breaks QR/NFC links** → warn before confirmation and make old-path behavior explicit.
- **Removing the map removes visual discovery** → keep the directory list clear with name, photo, description snippet, address text, and profile link; document that address text is the only location signal.
- **A long public-profile form can dominate Settings** → place it in a collapsible section expanded by default, consistent with the other settings sections.
- **Profile deletion depends on account-deletion flow** → add cleanup to the existing account-deletion path if available and keep manual profile deletion/unpublishing in Settings as the fallback.
