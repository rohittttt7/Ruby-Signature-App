# Android reference app analysis

Reviewed the developers’ Google Play listings and public product material on 3 December 2026. The source material documents the workflows listed below. These references informed navigation and content organisation in the existing Flutter app.

| Reference | Screens and workflows reviewed | Verified pattern and application to Ruby’s Signature | Deliberately excluded |
| --- | --- | --- | --- |
| [IKEA](https://play.google.com/store/apps/details?id=com.ikea.inter.shoppableapp) | Product discovery, room inspiration, favourites and lists | A home furnishing catalogue can serve browsing and inspiration together. Ruby’s Home leads with its own photography and links to featured collections, projects and consultations. | Shopping lists tied to stock, deals, checkout and delivery |
| [Pepperfry](https://play.google.com/store/apps/details?id=com.app.pepperfry) | Category discovery by room and style, furnishing imagery and product information | Use named collection cards, a searchable collection list and dedicated pages with galleries and a contextual enquiry action. Ruby’s website supplies nine collections. | Marketplace inventory, pricing, orders and fulfilment |
| [Houzz](https://play.google.com/store/apps/details?id=com.houzz.app) | Photo discovery by room, style and location, saved ideas and past projects | The Designs tab uses Ruby’s own project imagery, searchable project names and locations, room and style filters, and local saved references. | Professional marketplace, user reviews and community posting |
| [HomeLane](https://play.google.com/store/apps/details?id=com.homelane.customerapp) | Project details, support queries, status, notifications and account documents | The listing demonstrates clear separation between project details and service status. Ruby’s appointment flow keeps the customer’s request and review separate from the hand-off. | Customer accounts, automated status, contracts, payments and ticketing until an authorised backend exists |

I inspected the listing screenshots showing IKEA’s photo-led entry, Pepperfry’s furniture and décor presentation, Houzz’s search and photo discovery screen, and HomeLane’s project tracking presentation. Private, account-specific and region-dependent interactions remain outside the review. The HomeLane listing documents existing customer project support. Ruby’s consultation form and WhatsApp or email hand-off come from the brief and the existing app workflow.

The implementation uses Ruby’s own photographs, brand artwork and copy. APK inspection is limited to authorised, available files. The proprietary references were reviewed via their public material.

## Flutter architecture

Flutter’s guidance and the Compass sample separate UI state, repositories, services and domain data. This app keeps tab and form state in the feature widgets, reads JSON through an asset-bundle-backed catalog repository, uses a separate bookmark store, and hands off external actions through a contact launcher. It uses the existing Navigator and Material 3 widgets. An account, CRM or appointment integration can introduce a remote repository once an authorised API is available. [Flutter architecture](https://docs.flutter.dev/app-architecture) · [Compass case study](https://docs.flutter.dev/app-architecture/case-study) · [Compass sample](https://github.com/flutter/samples/tree/main/compass_app)
