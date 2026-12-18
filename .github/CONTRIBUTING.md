# Contributing to XMDial

[Русский](../CONTRIBUTING.md)

We welcome support for other Sony headphones, bug fixes, translations, documentation and interface improvements.

## How to help

- **Test a model.** [Suggest a device](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml). Include the model, firmware version and features you can test. If someone has already suggested your model, comment on that issue.
- **Add a device profile.** Read the [device profile guide in Russian](../docs/adding-device-support.md). Start with verified read-only capabilities. Specify what you tested on real hardware. Never rename an unknown model to match an existing profile.
- **Report a bug.** Include steps, expected behavior and actual results. Use the [security reporting instructions](../SECURITY.md) for vulnerabilities.
- **Suggest a feature.** Discuss the use case in [Issues](https://github.com/kennardy/xmdial/issues) before implementing it. You can submit documentation or translation fixes directly.

## Build and test

Use an Apple Silicon Mac with Xcode Command Line Tools, Swift 6.1 or later and Python 3. Run these commands from the root of your fork.

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh
python3 site/build.py --out .build/pages
python3 scripts/check-pages.py .build/pages
python3 site/build.py --out .build/pages-release --published
python3 scripts/check-pages.py .build/pages-release --published
```

Tests run without headphones. For protocol changes, include a synthetic fixture and check how the code handles incomplete and malformed responses. For UI changes, check every language in light and dark mode.

## Languages and documentation

Keep the app, website, guides, FAQ, privacy information, screenshots and READMEs consistent across languages. For a new translation, copy `Sources/Resources/en.lproj` to a directory named for your language code, such as `pl.lproj`. Translate the values in `Localizable.strings` and `InfoPlist.strings`. Keep keys, placeholders such as `{0}` and the one-entry-per-line format.

Add the language to `site/build.py`, provide matching files in `site/locales/`, `site/guide/` and `site/guides/`, add a localized README and link it from every other README. Run `python3 scripts/check-locales.py` and both website checks above.

## Before submitting a pull request

Describe the change and how you tested it. Keep unrelated work separate. Write commit messages in English using [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/). Keep raw Bluetooth captures, system logs, device names, personal paths and identifiers out of reports, screenshots and fixtures. List co-authors, sources and third-party licenses.

## Contribution terms

No agreement is needed to report a bug, suggest a model or test on your own device. For code, tests, translations, artwork and documentation, read the [XMDial Community License](../LICENSE) and [Contributor License Agreement](../CLA.md) before submitting. Contributors retain copyright. The CLA grants the project owner commercial rights, including use in paid features and subscriptions without royalties or revenue sharing.

After your last push, each external rightsholder must post the statement from [section 6 of the CLA](../CLA.md#6-how-to-agree) in a separate PR comment. Replace `FULL_COMMIT_SHA` with the full head SHA from `git rev-parse HEAD`. Repeat this after any change to the head SHA. A checkbox in a PR description does not record consent.

Identify any organization you represent and any third-party materials. Confirm that you have the necessary rights, including those of employers and clients. Contact [xmdial@icloud.com](mailto:xmdial@icloud.com) if a separate written agreement is needed. Keep personal documents off GitHub.

Maintainers verify each rightsholder, authority, third-party terms and the current SHA before merging or applying changes manually. Retain the CLA version and text, links to the PR and comments, accounts, dates, SHA and copies of consent outside the public repository. Leave the PR open if rights are unclear or consent is missing. Updated terms alone do not confer commercial rights over earlier contributions.

## Releases

Keep the version in `Info.plist` aligned with the corresponding heading in [the changelog](../CHANGELOG.md). Increment the build number and check `scripts/release-notes.sh vX.Y.Z`. After review and a successful CI run, a matching tag triggers the stable build and release. Follow the [publishing guide in Russian](../docs/publishing-site.md) to deploy the site and verify public downloads.
