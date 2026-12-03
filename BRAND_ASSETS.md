# Ruby’s Signature brand assets

| Asset | Source and purpose | Verification |
| --- | --- | --- |
| `assets/ruby/logo.webp` | Full Ruby’s Signature logo from the [website artwork](https://rubyssignature.com/wp-content/uploads/2024/05/Rubys-logo-file.webp) | Visually inspected in the previous native iteration. The bundled 1000 × 818 image matches the official download byte for byte. |
| `assets/ruby/wordmark.png` | [Official mobile wordmark](https://rubyssignature.com/wp-content/uploads/2024/11/Logo-Rubys-Words.png), used on Home and the Flutter loading screen | The homepage identifies this mobile header asset. The bundled image matches the official download byte for byte and the app preserves its proportions. |
| `android/app/src/main/res/drawable-xxxhdpi/signature_launch_wordmark.png` | Padded Android splash variant of the mobile wordmark | Transparent padding keeps the wordmark inside Android’s splash mask. The native and Flutter launch screens share a cream background. |
| `android/app/src/main/res/mipmap-*/ic_launcher.png` | Android launcher variants derived from the monogram artwork in the full Ruby’s logo | The assets use the company’s monogram across five densities. Explicit approval of this launcher crop is still needed for a public release. |
| Website favicon | [Site favicon](https://rubyssignature.com/favicon.ico) | The earlier native review found a default WordPress mark. The Android icon uses Ruby’s monogram. |
| `assets/ruby/hero-1.webp`, `studio-1.webp` and collection and project galleries | Actual [home](https://rubyssignature.com/), [products](https://rubyssignature.com/pro/) and [projects](https://rubyssignature.com/projects/) photography, resized for offline browsing | Each gallery is associated with its website collection or project in `catalog.json`. The founder portrait appears on the About page. |

The app uses forest green `#24483D` and cream `#F9F4ED` as interface colours inspired by the website artwork and existing app design. Headings use the platform serif and controls use Material typography. Confirmation of exact brand colour and type specifications is a release follow-up.
