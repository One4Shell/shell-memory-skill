---
name: shell-memory
description: Memoria di progetto persistente in micro-note Markdown compatibili con Obsidian, con protocollo rigido di lettura, ragionamento e salvataggio. Usa a inizio sessione (leggi NOW.md), quando discuti un problema o una decisione con l'utente, e quando emergono fatti, decisioni, errori o soluzioni durevoli.
license: MIT
compatibility: Solo bash/grep (nessuna dipendenza esterna). La memoria vive in memory/ alla radice del progetto.
---

# Shell Memory

Contesto chiaro, pochi token, memoria precisa e facile da ritrovare.
Regola base: leggi il minimo, salva solo ciò che dura, cita sempre con `[[...]]`.

## Struttura

```
memory/
├── NOW.md   # stato corrente: 3 righe, max 200 char
├── GOAL.md  # obiettivo: max 2 righe, max 200 char
├── MAP.md   # indice: solo "- [[tipo/nome]] tag1 tag2" (max 80 char/riga)
├── f/       # fatto verificato o vincolo
├── d/       # decisione + motivo
├── e/       # errore + causa + tentativi falliti
└── s/       # soluzione verificata + come testarla
```

Una nota = un concetto. Nome file kebab-case, senza estensione nei wikilink.

## Budget e scrittura (vincolante)

- Inizio sessione: leggi SOLO `memory/NOW.md`.
- Contesto: `grep -i "<termine>" memory/MAP.md`, poi apri max 3 note pertinenti.
- Mai `cat memory/MAP.md` intero, mai leggere cartelle o tutto `memory/`.
- `GOAL.md` solo se l'obiettivo non è chiaro da `NOW.md` o dalle note lette.
- Non ricopiare note nella risposta: cita `[[tipo/nome]]`.
- Non affermare nulla non scritto in una nota letta.
- Prima di scrivere: `grep -i "<chiave>" memory/MAP.md`. Se esiste, aggiorna; mai doppioni.
- Nota nuova: `memory/<tipo>/<nome>.md`, max 8 righe e 600 char. Aggiungi a `MAP.md`: `- [[tipo/nome]] tag1 tag2` (2–5 tag minuscoli, una parola; riusa tag esistenti prima di inventarne).
- Se cambia il passo operativo, riscrivi `NOW.md` (sempre 3 righe). Chiudi con `Saved: [[tipo/nome]]`.

## Discutere un problema (ordine obbligatorio)

1. **Contesto** — ≤3 righe da `NOW.md` e note lette, con wikilink. Se manca qualcosa, dillo.
2. **Problema** — 1 riga, precisa.
3. **Opzioni** — max 3, ognuna 1 riga: azione + costo/rischio.
4. **Domanda** — una sola se serve scelta utente. Scelta utente = non decidere da solo.
5. **Chiusura** — dopo la scelta salva in `d/` (scelta + motivo), aggiorna `NOW.md`, rispondi `Saved: [[tipo/nome]]`.

Se l'utente chiede solo di ragionare o discutere, non modificare file di progetto: prima si decide, poi si agisce.
Debug: usa `e/` e `s/`. Vincolo scoperto: usa `f/`.

## Quando salvare (tutti e 3 i criteri)

1. **Durevole** — serve in sessione futura.
2. **Non ovvia** — non già evidente in codice o conversazione.
3. **Verificata** — prova (file, comando, output); altrimenti `(ipotesi)` nel titolo.

Se manca un criterio, non salvare.
**Mai salvare**: segreti, token, credenziali, dump codice, log lunghi, chiacchiere, opinioni non decise.

## Formato nota (rigido)

```markdown
# Titolo chiaro e autosufficiente
- dato: <1 riga>
- prova: <file | comando | output>
- vedi: [[tipo/nome]]
```

- Titolo ≤8 parole, comprensibile senza contesto. `(ipotesi)` nel titolo se non verificato.
- `vedi:` solo se la nota collegata esiste.
- Nota superata: aggiorna il contenuto oppure scrivi `- superata da [[tipo/nome]]`; no doppioni.

## File di stato (formato rigido)

`NOW.md` — esattamente 3 righe:

```
- situazione: ...
- blocco: nessuno | ...
- prossimo passo: ...
```

`GOAL.md` — max 2 righe:

```
- obiettivo: ...
- fatto quando: ...
```

`MAP.md` — solo righe indice, una per nota, ordine alfabetico, nessuna prosa.

## Se `memory/` non esiste

Fai UNA domanda: qual è l'obiettivo del progetto. Poi crea:

```bash
mkdir -p memory/f memory/d memory/e memory/s
printf -- '- situazione: avvio\n- blocco: nessuno\n- prossimo passo: definire GOAL\n' > memory/NOW.md
printf -- '- obiettivo: %s\n' "<obiettivo>" > memory/GOAL.md
: > memory/MAP.md
```

## Autoverifica prima di rispondere

`NOW.md` letto e ≤3 note aperte? Nota ≤8 righe/600 char, indicizzata, non duplicata? `NOW.md` aggiornato se passo cambiato? Se salvato, risposta finisce con `Saved: [[tipo/nome]]`?
