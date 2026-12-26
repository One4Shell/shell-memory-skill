# shell-memory

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)

Una skill per **Pi** (e per qualsiasi agente compatibile con la specifica
[Agent Skills](https://agentskills.io/specification)) che dà al progetto una
memoria persistente fatta di micro-note Markdown, leggibili anche da Obsidian.

La memoria vive in `memory/` nella radice del progetto: file piccolissimi
(massimo 8 righe / 600 caratteri per nota) con wikilink `[[...]]`, così
l'agente legge solo ciò che serve senza caricare contesto inutile.

## Come funziona

```
memory/
├── NOW.md   # situazione, blocco, prossimo passo (3 righe, max 200 caratteri)
├── GOAL.md  # risultato da raggiungere (2 righe, max 200 caratteri)
├── MAP.md   # indice: - [[tipo/nome]] tag1 tag2 (max 80 caratteri/riga)
├── f/       # fatti e vincoli
├── d/       # decisioni e motivi
├── e/       # errori, cause, tentativi falliti
└── s/       # soluzioni verificate e come testarle
```

All'avvio della sessione l'agente:

1. legge solo `memory/NOW.md`;
2. se serve contesto, cerca in `memory/MAP.md` con `grep -i "<termine>"` e apre
   al massimo 3 note pertinenti;
3. legge `memory/GOAL.md` solo se l'obiettivo non è chiaro.

Per discutere un problema con l'agente il protocollo è rigido: contesto
(≤3 righe con wikilink) → problema (1 riga) → max 3 opzioni (azione + costo)
→ una sola domanda se serve una scelta. Se l'utente chiede solo di ragionare,
l'agente non modifica file di progetto. Le note non si ricopiano nella
risposta: si citano con `[[tipo/nome]]`.

Durante il lavoro salva solo le informazioni **durevoli, non ovvie e
verificate** (tutti e 3 i criteri; se manca qualcosa `(ipotesi)` nel titolo).
Mai segreti, credenziali o contenuti già evidenti nel codice:

| Tipo | Cartella | Cosa contiene |
|---|---|---|
| Fatto / vincolo | `f/` | dato verificato, limite del progetto |
| Decisione | `d/` | scelta fatta e motivo |
| Errore | `e/` | errore, causa, tentativi falliti |
| Soluzione | `s/` | fix verificato e come testarlo |

Regole principali:

- una nota = un concetto, max 8 righe / 600 caratteri: dato, prova
  (file/comando/output), link `vedi: [[tipo/nome]]`;
- titolo chiaro e autosufficiente (≤8 parole), comprensibile senza contesto;
- se una nota esiste già viene aggiornata, non duplicata;
- un'informazione non verificata si segna con `(ipotesi)` nel titolo;
- ogni nota nuova viene indicizzata in `MAP.md` con 2–5 tag (riusando i tag
  esistenti quando possibile);
- se cambia il passo operativo, `NOW.md` viene riscritto (sempre 3 righe);
- la risposta all'utente dopo un salvataggio è `Saved: [[tipo/nome]]`;
- prima di rispondere l'agente esegue una breve autoverifica (budget di
  lettura, limiti nota, indice, `NOW.md`).

Nessuna affermazione su fatti di progetto senza una nota letta: le note vanno
citate con wikilink, non ricopiate.

Se `memory/` non esiste, la skill lo crea dopo aver chiesto l'obiettivo.

## Installazione

### Con `npx skills` (consigliato)

```bash
# Progetto corrente (linka la skill nella directory dell'agente rilevato)
npx skills add One4Shell/shell-memory-skill --skill shell-memory

# Solo per un agente specifico
npx skills add One4Shell/shell-memory-skill --skill shell-memory -a <agente>

# A livello utente (scope globale invece che di progetto)
npx skills add One4Shell/shell-memory-skill --skill shell-memory -g

# Copia i file invece di creare un symlink
npx skills add One4Shell/shell-memory-skill --skill shell-memory --copy
```

Opzioni utili di `skills add`:

| Opzione | Effetto |
|---|---|
| `-s, --skill <nome>` | Seleziona la skill nel repository (qui `shell-memory`) |
| `-a, --agent <agenti>` | Installa negli agenti indicati (usa `'*'` per tutti) |
| `-g, --global` | Installa a livello utente invece che nel progetto |
| `-p, --project` | Forza l'installazione nel progetto |
| `--copy` | Copia i file invece di linkarli |
| `-l, --list` | Elenca le skill disponibili nel repository senza installare |
| `-y, --yes` | Salta le conferme interattive |
| `--no-gitignore` | Non aggiungere i percorsi installati al `.gitignore` |

Per rimuovere la skill:

```bash
npx skills remove shell-memory            # scope progetto
npx skills remove shell-memory -g         # scope utente
```

L'installazione genera `skills-lock.json` (e può aggiungere i percorsi a
`.gitignore`): utile versionarlo per ripristinare la skill con
`npx skills install`. Se preferisci evitare il lockfile, aggiungi
`--no-lockfile`.

### Con `install.sh` (nessun npm)

```bash
# Progetto corrente → .pi/skills/shell-memory
./install.sh

# Da remoto via curl
curl -fsSL https://raw.githubusercontent.com/One4Shell/shell-memory-skill/main/install.sh | bash

# Stile Agent Skills → .agents/skills/shell-memory
./install.sh --agents

# Claude-style → .claude/skills/shell-memory
./install.sh --claude

# A livello utente → ~/.pi/agent/skills/shell-memory
./install.sh --global

# Sovrascrivere file esistenti
./install.sh --force
```

Opzioni disponibili:

| Opzione | Effetto |
|---|---|
| `--dir <path>` | Radice del progetto in cui installare (default: directory corrente) |
| `--path <path>` | Percorso di installazione personalizzato, relativo a `--dir` |
| `--agents` | Scorciatoia per `--path .agents/skills/shell-memory` |
| `--claude` | Scorciatoia per `--path .claude/skills/shell-memory` |
| `--global` | Installa in `~/.pi/agent/skills/shell-memory` |
| `--force` | Sovrascrive i file già presenti (default: li salta) |
| `-h`, `--help` | Mostra l'aiuto |

### Manuale

Copia la cartella `skills/shell-memory/` in una delle directory scoperte da Pi:

| Scope | Path |
|---|---|
| Progetto (Pi) | `.pi/skills/shell-memory/` |
| Progetto (Agent Skills) | `.agents/skills/shell-memory/` |
| Utente | `~/.pi/agent/skills/shell-memory/` |
| Claude | `.claude/skills/shell-memory/` |

Dopo modifiche a una skill in una sessione attiva serve `/reload`.

## Uso

In linguaggio naturale:

```text
Leggi la memoria del progetto e dimmi a che punto siamo.
Salva questa decisione in memoria.
Cerca in memoria se avevamo già visto questo errore.
```

Oppure forzala esplicitamente:

```text
/skill:shell-memory aggiorna NOW.md con il prossimo passo
```

La `description` nel frontmatter fa sì che Pi la selezioni anche da sola quando
il task riguarda stato del progetto, decisioni, errori ricorrenti o soluzioni
già verificate.

### Esempio

```markdown
<!-- memory/f/api-rate-limit.md -->
# Rate limit API a 100 req/min
- dato: superata la soglia il server risponde 429 con Retry-After
- prova: curl → 429 in tests/rate.test.sh
- vedi: [[s/retry-backoff]]

<!-- memory/s/retry-backoff.md -->
# Retry con backoff esponenziale
- fix: 5 tentativi, base 500ms, rispetto di Retry-After
- prova: tests/rate.test.sh verde
- vedi: [[f/api-rate-limit]]
```

## Struttura del repository

```
shell-memory-skill/
├── install.sh                     # installer senza dipendenze
├── LICENSE
├── README.md
└── skills/
    └── shell-memory/
        └── SKILL.md               # istruzioni della skill
```

## Requisiti

- Un agente che carichi le skill Agent Skills (consigliato **Pi**).
- `bash` e `grep` per gli script e le ricerche in memoria: nessuna dipendenza
  esterna, nessun Python, nessun npm.

## Riferimenti

- Agent Skills specification: <https://agentskills.io/specification>
- Documentazione Pi: <https://github.com/badlogic/pi-mono>

## Licenza

MIT — vedi [LICENSE](./LICENSE).
