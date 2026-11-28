# Development Phases
- [x] Phase 1: CIDC Foundation (structure started)
- [~] Phase 3: Programming Language Registry (data/languages.json, starter)
- [~] Phase 4: Code File Format Registry (data/file-formats.json, starter)
- [~] Phase 8: AI/UI Gateway (src/server.js, read-only starter)
- [ ] Phase 2, 5, 6, 7, 9, 10: not started

Everything in data/ is `draft` until verified by a human. Nothing is auto-verified.

## Update: data registries
- [~] Registries added (all `draft`): frameworks, databases, protocols, tools, platforms; templates are descriptors only (no bundled source code).
- [~] Gateway exposes the new registries read-only (`GET /api/cidc/<registry>`, `POST /api/cidc/search|retrieve`).
- [ ] Human verification of source, license and version for every item is still pending.

## Update: code templates
- [~] `templates-src/<template_id>/` មានកូដគំរូសម្រាប់គ្រប់ templates ក្នុង `data/templates.json`។
- [~] `POST /api/cidc/scaffold` (read-only) + `scripts/scaffold.js` (CLI) + `scripts/termux-setup.sh`។
- [~] `npm run validate` ពិនិត្យថា template ទាំងអស់មានកូដ និង placeholder ត្រឹមត្រូវ។
- [~] មនុស្សត្រូវ build/run template នីមួយៗ មុនប្ដូរ status ទៅ `verified` (ធ្វើបានមួយផ្នែក៖ គំរូដែលសាកល្បងរួចជា `verified` ហើយដែលនៅសល់នៅ `draft`)។
