# formazione_sou – DevOps Academy

Repository del mio percorso nella **DevOps Academy di Sourcesense** (Mattia Minelli): 6 mesi full-time, iniziata il **15/10/2026**.

Qui raccolgo note, lezioni, esercizi e report settimanali. La parte più importante è la **Track 1 – Linux System Administration & Networking**, che si chiude con un esame verso **metà gennaio 2027**. Come obiettivo personale studio per arrivare al livello dell'esame **Red Hat EX200 (RHCSA)**.

---

## Struttura del repository

```
formazione_sou/
├── README.md              ← questo file
├── PIANO_STUDIO.md        ← piano di studio e checklist degli argomenti
├── CLAUDE.md              ← istruzioni per Claude, usato come "professore"
├── .gitignore
├── .claude/settings.json  ← permessi di Claude Code per questo progetto
├── docs/
│   ├── README.md          ← indice della documentazione
│   ├── libro/             ← libro di testo, un capitolo per argomento
│   ├── resoconti/         ← i miei report settimanali per l'Academy
│   ├── resoconti-chat/    ← resoconto di ogni sessione di studio con Claude
│   ├── test/              ← test, quiz e simulazioni, con l'esito
│   └── glossario/         ← inglese tecnico delle pagine man
└── studio/                ← lezioni a problemi (scripting e AdminLinux) e laboratorio
```

| Percorso | Cosa contiene |
|---|---|
| [`PIANO_STUDIO.md`](PIANO_STUDIO.md) | Routine settimanale, argomenti delle track, checklist dei progressi |
| [`docs/README.md`](docs/README.md) | Indice di tutta la documentazione e cronologia delle sessioni |
| [`docs/libro/`](docs/libro/README.md) | Lezioni teoriche in stile libro di testo, dal basso livello (kernel, file system, processi) fino ai comandi |
| [`studio/`](studio/README.md) | Lezioni di scripting e di comandi a problemi, con correttore automatico |

---

## Laboratorio

- ‹VM: distribuzione, hypervisor, dischi›
- ‹Accesso dal Mac (es. SSH)›
- Regola di studio: prima `man`, `info`, `--help` e `/usr/share/doc`, come all'esame EX200, dove non c'è internet.

---

## Come è prodotto il materiale

- **Scritti da me:** i report settimanali (`docs/resoconti/`), le soluzioni degli esercizi, le risposte ai test e la checklist del piano di studio.
- **Scritti con Claude (Anthropic), usato come professore:** il libro di testo (`docs/libro/`), i resoconti delle sessioni (`docs/resoconti-chat/`), le domande dei test e il glossario.

Claude segue le regole di [`CLAUDE.md`](CLAUDE.md): non risolve gli esercizi al posto mio, dà aiuti graduali (prima il *cosa*, poi un indizio, solo alla fine la spiegazione completa), fa domande per verificare che ho capito e non scrive i report settimanali.

## Provenienza

La struttura del repository, il metodo descritto in `CLAUDE.md`, il piano di studio e il lab AdminLinux vengono dal repository di un collega dell'Academy, Domenico Nasso ([dnass0/formazione_sou](https://github.com/dnass0/formazione_sou)), ripulito dal suo percorso personale per ripartire da zero. Le lezioni di scripting vengono a loro volta dal repository di Giulio Romano ([DMGiulioRomano/formazione_sou](https://github.com/DMGiulioRomano/formazione_sou)). Le parti derivate dalle guide Rocky Linux restano sotto licenza CC BY-SA 4.0.
