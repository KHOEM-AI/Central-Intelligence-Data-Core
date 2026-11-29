# Central Intelligence Data Core (CIDC)
KHOEM-AI | ស្នូលទិន្នន័យបញ្ញាកណ្ដាល

មជ្ឈមណ្ឌលទិន្នន័យកណ្ដាលរបស់ KHOEM-AI។ មានតែ KHOEM-AI AI/UI ប៉ុណ្ណោះដែលទាញយកទិន្នន័យតាម Gateway។

## រចនាសម្ព័ន្ធ
- `data/` : languages, file-formats, templates, frameworks, databases, protocols, tools, platforms, modules, schema
- `src/server.js` : API Gateway :8800 (read-only, Bearer token)
- `src/ui.js` + `ui/index.html` : Dashboard :5190
- `scripts/validate.js` : Data Validation
- `docs/SPEC.md` : ឯកសារផែនការដើម, `docs/PHASES.md` : ដំណាក់កាល

## ប្រើ (Termux)
Token ទុកក្នុង `~/.cidc_env` (មិន push): `export CIDC_TOKEN=...`
- រត់ជាមួយសេវាផ្សេង៖ `ai` (launcher នៅ repo KHOEM_AI បន្ថែម CIDC API :8800 និង UI :5190)
- រត់តែឯង៖ `source ~/.cidc_env && PORT=8800 npm start` និង `UI_PORT=5190 npm run ui`
- ពិនិត្យទិន្នន័យ៖ `npm run validate`

ស្ថានភាពទិន្នន័យទាំងអស់ = `draft` រហូតដល់ត្រូវបានផ្ទៀងផ្ទាត់។


## Search filters
`POST /api/cidc/search` body: `collection` (required), `query`, `verification_status`, `language`, `domain`, `category`, `kind`, and optional `limit` (max 500) + `offset`. `count` is always the total before paging.

## Code Templates (templates-src/)
ឯកសារកូដគំរូពិតប្រាកដ (web, api, mobile, desktop, cli, library, ai-ml, data, iot, game, blockchain, database, devops, automation, security)។ ស្ថានភាពនៃ Template នីមួយៗ ត្រូវបានកំណត់ជា `verified` ឬ `draft` តាមលទ្ធផលនៃការសាកល្បង។
គំរូដែលបាន build/run លើ Termux ពិតប្រាកដ ត្រូវបានកំណត់ `verified` (ពិនិត្យចំនួនដោយ `npm run scaffold -- list`)។ ដែលនៅសល់ជា `draft`។

- បង្កើតគម្រោងក្នុង Termux (មិនបាច់ nano)៖ `npm run scaffold -- new web-static my-site ~/my-site`
- បញ្ជី៖ `npm run scaffold -- list [category]` · មើលលម្អិត៖ `npm run scaffold -- show <template_id>`
- AI/UI ទាញតាម Gateway៖ `POST /api/cidc/scaffold` body `{"template_id":"web-static","name":"my-site"}` ត្រឡប់ `files[{path,content,executable}]` + `run/build/test`
- `GET /api/cidc/template-sources` បញ្ជី template ដែលមានកូដ

សូមមើល `docs/TEMPLATES.md`។

<!-- ai-api-docs -->
## ពាក្យបញ្ជា ai
`ai.sh` ក្នុង repo នេះជា wrapper ស្តើង។ launcher ពិតនៅ `~/KSV/ai.sh` (ប្រភពតែមួយ)។

- `./ai.sh run | stop | restart | status | check` ដូចពាក្យ `ai`
- `./ai.sh status` បង្ហាញ CIDC API :8800 និង CIDC UI :5190
- `./ai.sh check` តេស្ត CIDC health និង UI រួមជាមួយសេវាផ្សេងៗ
- ប្រើ launcher ផ្សេង៖ `KSV_LAUNCHER=/path/to/ai.sh ./ai.sh status`

## API
Base: `http://127.0.0.1:8800` (read-only)។ route ផ្សេងក្រៅពី health ត្រូវការ `Authorization: Bearer $CIDC_TOKEN` (token ក្នុង `~/.cidc_env` មិន push)។

| Route | មុខងារ |
|---|---|
| `GET /api/cidc/health` | ពិនិត្យស្ថានភាព (មិនត្រូវការ token) |
| `POST /api/cidc/search` | ស្វែងរកក្នុង collection (មើល Search filters) |
| `POST /api/cidc/scaffold` | ទាញ files របស់ template |
| `GET /api/cidc/template-sources` | បញ្ជី template ដែលមានកូដ |
| `GET /api/cidc/version` | កំណែ API |
| `GET /api/cidc/statistics` | ស្ថិតិទិន្នន័យ |
| `GET /api/cidc/modules` | បញ្ជី modules |
| `GET /api/cidc/languages` | បញ្ជីភាសា |
| `GET /api/cidc/file-formats` | បញ្ជី file formats |
| `GET /api/cidc/templates` | បញ្ជី templates |
| `POST /api/cidc/retrieve` | ទាញទិន្នន័យពី collection |

ឆ្លងកាត់ KI gateway៖ `/gw/cidc/...` (ឧ. `/gw/cidc/health`) ដោយប្រើ header `x-ki-token`។

ឧទាហរណ៍៖

    source ~/.cidc_env
    curl -s http://127.0.0.1:8800/api/cidc/health
    curl -s -X POST http://127.0.0.1:8800/api/cidc/search \
      -H "Authorization: Bearer $CIDC_TOKEN" -H "Content-Type: application/json" \
      -d '{"collection":"languages","query":"python","limit":5}'

<!-- ai-ports -->
## Ports (កុំឱ្យជាន់គ្នា)
សេវាទាំងអស់រត់ព្រមគ្នាដោយ `ai` ដូច្នេះមិនអាចប្រើលេខ port ដូចគ្នាបានទេ។ ប្រភពពិតគឺ `~/KSV/ai.sh`។

| Port | សេវា | Repo |
|---|---|---|
| 3000 | KSV API | KSV/khoem-now |
| 3100 | EI-T API | EI-T |
| 4000 | KSV gateway | KSV/gateway |
| 5001 | KI API | KI |
| 5173 | KSV UI | KSV/khoem-now |
| 5175 | AI UI | ai-project/AI |
| 5176 | MI-K 3D | MI-K-VISION-3D |
| 5177 | VTH vault (`/VTH/`) | VTH/khoem-now |
| 5178 | EI-T web (static calculator) | EI-T |
| 5180 | CAI scan | CAI |
| 5181 | CAI share | CAI |
| 5190 | CIDC UI | Central-Intelligence-Data-Core |
| 8088 | KHOEM-AI database (debug) | KSV |
| 8787 | AI backend | ai-project/AI |
| 8790 | KHOEM_AI API | KHOEM_AI |
| 8799 | IQ-AI media | IQ-AI |
| 8800 | CIDC API | Central-Intelligence-Data-Core |
| 9300 | phone torch | KSV/gateway |
| 9301 | phone bridge | KSV/gateway |
| 27017 | KHOEM-AI database | KSV |

ច្បាប់ port ថ្មី៖ ជ្រើសលេខដែលមិនមានក្នុងតារាង ដាក់ `--strictPort` ឱ្យ Vite ឈប់ជំនួសឱ្យលោតទៅលេខផ្សេងដោយស្ងាត់ៗ ហើយបន្ថែមជួរក្នុងតារាងនេះ។
