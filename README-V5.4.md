# BioGuard 365 V5.4

## Release contents
- V5.3 offline-first registry retained.
- Installable PWA manifest and app icon.
- Service worker caches the app shell for offline launch.
- Online/offline status and install guidance.
- No government API key required for manual collection, registration, filtering, and CSV export.

## Deploy
Deploy branch `feature/bioguard365-v5-4-pwa-offline` to the linked Vercel project as a Preview deployment. Validate the preview before promoting any production domain.

## Offline limitations
- Registry and diagnostic records remain in the current browser's localStorage. They do not sync across devices or staff.
- Offline launch caches the app shell and sample CSV. External map tiles, Leaflet/XLSX CDN assets, AI endpoints, and source websites still require connectivity unless separately cached.
- PWA install and service worker require HTTPS (localhost is also supported by browsers for development).
- The application is a non-official prototype. Data must be verified against original agency sources. A sample extract is not a complete or real-time national case feed.

## Data workflow
1. Open KAHIS / MAFRA / NIWDC source links.
2. Download a public CSV/Excel file where available, or use the provided CSV template.
3. Register the source name, source URL, and source type.
4. Review imported / duplicate / rejected row counts.
5. Export the consolidated CSV for controlled transfer to an authorized system.

## Next production prerequisites
- Organization-approved identity provider and role model.
- Central database, encrypted transport, access logging, backup and restore policy.
- Data governance: field definitions, source lineage, validation workflow, retention and correction policy.
- Security review, accessibility testing, and approved hosting.
