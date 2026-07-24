# ALICE — Dog & Cat Vet AI (The Vet Station)

**ALICE** = *Always Loving, Informed, Calm Evaluation.*
A companion-animal (dogs & cats) health assistant for pet owners. Cloned from the
proven **DAVE** engine — same machine, pointed at pet knowledge and pet records.

Part of **The Vet Station**: a front desk (Gateway) routes you to the right vet by
species. Dave staffs the barn (livestock). Alice is the new hire for the house (dogs
& cats). Each vet keeps its own SEPARATE knowledge base — that separation is the
safety mechanism (cattle doses can kill pets; the two brains never mix).

---

## Service facts (Server Atlas)

```
SERVICE:  ALICE
DOMAIN:   https://alice.sagewire.dev
SERVER:   159.203.129.179
PORT:     5006                      (Dave is 5005)
REPO:     voidwalker-sagewire/sagewire-alice-service
HEALTH:   https://alice.sagewire.dev/health
STATUS:   (set when deployed)
```

---

## What's the same as Dave (don't touch — it's proven)
- Dynamic sheet reading (no hardcoded columns; add/rename freely)
- Current-date injection (Alice knows what day it is; ages compute correctly)
- Duplicate/multiple-pet ranking + disambiguation
- Persistent-volume knowledge base
- CPU-only torch (build won't die on the small server)
- Standard `/health`, memory, photo support, TTS-ready

## What's different (Alice's identity)
- **Separate knowledge base**: collections `alice_pet_knowledge` / `alice_pet_memory`
- **Pet tabs**: searches `Pets`, `Visits`, `Vaccinations` (not Ranch/Calf Tracker)
- **Dogs-&-cats system prompt** with aggressive **pet-toxicity emergency triggers**
  (chocolate, xylitol, grapes, lilies, Tylenol-for-cats, antifreeze, rat poison,
  blocked male cats, large-breed bloat/GDV, etc.) and ASPCA Poison Control number.
- **Steady-nurturing voice** — calm the scared pet parent first.

---

## Endpoints
- `GET  /health` — SageWire-standard health check.
- `GET  /vet/health` — legacy health.
- `GET  /vet/status` — knowledge + memory doc counts.
- `POST /vet/ask` — main endpoint.

### `/vet/ask` request (JSON)
```json
{
  "question": "my dog ate a chocolate bar, what do I do?",
  "tag_epc": "Snuggles",
  "herdmate_sheet_id": "<the pet-records sheet id>",
  "operation": "The Vet Station"
}
```
(`tag_epc` carries the pet's name/id; `herdmate_sheet_id` is your pet-records sheet.)

---

## Alice's brain is a PERSISTENT VOLUME
Mount a volume at `/data`, set `CHROMA_DB_PATH=/data/alice_pet_db`.

Build her knowledge base once (then it persists):
```bash
python alice_vet_ingest.py --url-list pet_sources.txt
# or a single source:
python alice_vet_ingest.py --url https://...
```
Sources: reputable dog/cat vet references (vet-school extension, AVMA/ASPCA public
guidance). Keep it companion-animal only — never mix in Dave's cattle sources.

---

## Environment variables
| Var | Required | Purpose |
|---|---|---|
| `ANTHROPIC_API_KEY` | ✅ | Claude API key. Never hardcode. |
| `CREDENTIALS_FILE` | ✅ | Google service-account JSON (mount at `/data/credentials.json`). |
| `CHROMA_DB_PATH` | ✅ (prod) | Persistent path to Alice's pet-knowledge DB. |
| `CLAUDE_MODEL` | optional | Defaults to `claude-haiku-4-5-20251001`. |
| `RAG_SERVICE_URL` | optional | General RAG service for non-pet docs. |
| `PORT` | optional | Defaults to `5006`. |

---

## Deploy ritual (same as Dave — it worked)
1. Repo: `sagewire-alice-service` with these files.
2. DNS (Porkbun): A record `alice` → `159.203.129.179`.
3. Coolify: Dockerfile build pack, Port 5006, Domain `https://alice.sagewire.dev`,
   add persistent volume at `/data`, env vars, mount `credentials.json`.
4. Deploy (swap already added on the server, so the build has room).
5. Copy `credentials.json` onto the volume; ingest the pet knowledge base.
6. `curl -s https://alice.sagewire.dev/health` → expect `service: ALICE`, docs count.
7. Test `/vet/ask` with a pet question (try the chocolate one — should go EMERGENCY).
8. Add to Server Atlas; add Alice to the Vet Station front desk routing.
