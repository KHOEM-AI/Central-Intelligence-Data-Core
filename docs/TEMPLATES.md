# Code Templates

Each folder in `templates-src/` matches one `template_id` in `data/templates.json` and holds starter source files.

## Placeholders
| Token | Example for `my-cool-app` |
|---|---|
| `__NAME__` | `my-cool-app` |
| `__SNAKE__` | `my_cool_app` |
| `__TITLE__` | `My Cool App` |
| `__PASCAL__` | `MyCoolApp` |

Name rule: lowercase letters, digits and `-`, starting with a letter (max 41 chars). Some folder names are fixed on purpose (`mycli`, `mypkg`, `my_app`, `MyApi.csproj`, `MySketch`); rename them after scaffolding.

## CLI
    node scripts/scaffold.js list web
    node scripts/scaffold.js show api-node-express
    node scripts/scaffold.js new api-node-express my-api ~/my-api

## Gateway (for the AI)
    curl -s -H "Authorization: Bearer $CIDC_TOKEN" -X POST http://127.0.0.1:8800/api/cidc/scaffold \
      -d '{"template_id":"web-static","name":"my-site"}'

Response: `{template_id, name, files:[{path, content, executable}], run, build, test, scaffold, verification_status}`. The gateway never writes files; the caller saves them (set the mode to 755 when `executable` is true).

## Notes
- `mobile-flutter`: `android/` and `ios/` come from `flutter create .` (see its README).
- `mobile-ios-swiftui`: `.xcodeproj` comes from `xcodegen generate` using `project.yml`.
- No template is auto-verified: `verified` is set by hand only after a human builds/runs it (e.g. on Termux); the rest stay `draft`.
