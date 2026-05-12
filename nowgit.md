# Git Repositories

## Main App (iOS Application)

| Item | Value |
|------|-------|
| **Repository Name** | Dewy |
| **Git URL** | git@github.com:asunnyboy861/Dewy.git |
| **Repo URL** | https://github.com/asunnyboy861/Dewy |
| **Visibility** | Public |
| **Primary Language** | Swift |
| **GitHub Pages** | ✅ **ENABLED** (from `/docs` folder) |

## Policy Pages (Deployed from Main Repository /docs)

| Page | URL | Status |
|------|-----|--------|
| Landing Page | https://asunnyboy861.github.io/Dewy/ | ✅ Active |
| Support | https://asunnyboy861.github.io/Dewy/support.html | ✅ Active |
| Privacy Policy | https://asunnyboy861.github.io/Dewy/privacy.html | ✅ Active |
| Terms of Use | https://asunnyboy861.github.io/Dewy/terms.html | ✅ Active |

## Repository Structure

```
Dewy/
├── Dewy/                          # iOS App Source Code
│   ├── Dewy.xcodeproj/            # Xcode Project
│   ├── Dewy/                      # Swift Source Files
│   │   ├── Views/
│   │   ├── Models/
│   │   ├── ViewModels/
│   │   ├── Services/
│   │   ├── Utilities/
│   │   └── ...
│   └── DewyWidget/                # Widget Extension
├── docs/                          # Policy Pages (GitHub Pages source)
│   ├── index.html
│   ├── support.html
│   ├── privacy.html
│   └── terms.html
├── .github/workflows/
│   └── deploy.yml
├── us.md
├── keytext.md
├── capabilities.md
├── icon.md
├── price.md
└── nowgit.md
```
