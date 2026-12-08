# Abscondix

![Abscondix](app/design/brand_icon.svg)

**Personal and family data, end-to-end encrypted. Your data, your keys, your control.**

## Screenshots

| | | |
|---|---|---|
| ![Ledger overview](screenshots/01-ledger-overview.jpg) | ![Budget](screenshots/02-budget.jpg) | ![Quick add](screenshots/03-quick-add.jpg) |
| ![Assets](screenshots/04-assets.jpg) | ![Vault](screenshots/05-vault.jpg) | ![Health](screenshots/06-health.jpg) |
| ![Emergency kit](screenshots/07-emergency-kit.jpg) | ![Today](screenshots/08-today.jpg) | |

*Real device screenshots (Android, English UI) — all data shown is demo data,
encrypted on-device.*

## What is Abscondix?

Abscondix is a privacy-first personal data platform that covers the essential
areas of your digital life — all protected by end-to-end encryption (E2EE).
The server stores only ciphertext; your encryption keys never leave your
devices.

| Domain | What it does |
|---|---|
| 📋 **Ledger** | Multi-book expense tracking, budgets, forecasts, multi-currency accounts, CSV import (Alipay/WeChat/JD) |
| 📦 **Items** | Physical & digital asset inventory with locations, warranty reminders, subscription detection |
| 💊 **Health** | Doctor visits, medications, metrics, exam records (opt-in, equally encrypted) |
| 📅 **Schedule** | Recurring events, reminders, completion tracking |
| 🔐 **Vault** | Passwords, IDs, TOTP codes, bank cards, SSH keys — TOTP computed on-device |
| 🆘 **Emergency Kit** | Pre-package critical data for trusted contacts with a waiting period |
| 👨‍👩‍👧 **Family Sharing** | Share selected data with family members, granular permissions |

## Why E2EE matters

Most apps promise "we take your privacy seriously." Abscondix makes a
stronger claim: **we can't read your data even if we wanted to.**

- Your master passphrase derives encryption keys **on your device** (Argon2id)
- Data is encrypted **before** it leaves your device (AES-256-GCM)
- The server stores **only ciphertext** — no plaintext, no keys, no ability to decrypt
- We can't recover your passphrase (zero-knowledge) — **you** hold the keys

This isn't a policy promise. It's how the system is built.

## Getting started

### Download

| Platform | Source |
|---|---|
| Android | [Download APK](https://abscondix.com/app/abscondix-latest.apk) or Google Play (coming soon) |
| iOS | App Store (coming soon) |
| Web | [abscondix.com/app](https://abscondix.com/app/) |

### Build from source

```bash
git clone https://github.com/abscondix/abscondix.git
cd abscondix/app
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Requirements: Flutter 3.47+, Dart 3.x. See [CONTRIBUTING.md](CONTRIBUTING.md)
for detailed setup.

## Repository structure

```
app/          Flutter client (Android, iOS, Web)
docs/         Design specifications
e2e/          Visual regression golden baselines
scripts/      CI and quality-check scripts
```

The hosted service (API, database, billing) is **not** in this repository.
The client works with any compatible server — including the hosted service
at [abscondix.com](https://abscondix.com).

## Privacy commitment

- **We collect the minimum**: email (registration/recovery), usage volume,
  last active date, device count
- **We do NOT collect**: your data content (E2EE — technically impossible),
  behavioral tracking, cross-site tracking, third-party analytics
- **No ads, no tracking SDKs, no data selling**
- **Full export anytime**: JSON/CSV, self-service in the app

See [SECURITY.md](SECURITY.md) for the full security policy and threat model.

## License

**AGPL-3.0** with [store distribution exception](LICENSE-EXCEPTION.md).

The AGPL ensures that any modifications to the client remain open source.
The store exception allows distribution via Apple App Store and Google Play,
whose terms are incompatible with AGPL — similar to how Signal, Element,
and Telegram handle this.

## FAQ

**Q: What happens if I forget my master passphrase?**
A: Without your 12-word recovery code, cloud data is unrecoverable. This is
a design property of E2EE — we genuinely cannot help. Back up your recovery
code when prompted.

**Q: Can I use Abscondix without the cloud?**
A: Yes. Local recording works fully offline. Cloud sync is an optional
subscription.

**Q: Is this open source?**
A: The client is fully open source (this repository). The hosted service
is not — but it only stores ciphertext, so open-sourcing it would reveal
no privacy advantage.

**Q: How is this different from [Signal/Proton]?**
A: Those focus on communication (messaging/email). Abscondix focuses on
**personal data management** — finances, health records, inventory,
passwords — with the same E2EE guarantees.

---

© 2026 Abscondix Contributors. Licensed under AGPL-3.0 with store exception.

## Known limitations

- **Partial error messages are not localized yet**: some sync/account/group
  error messages currently surface in Chinese on non-Chinese locales.
  Migration to translated error codes is in progress. Contributions welcome
  (see `app/lib/core/errors.dart` for the error-code registry).
