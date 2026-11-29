# Espionage Island (Adventure D) — Amstrad CPC disassembly

This project documents the Amstrad CPC version of *Espionage Island*, a text
adventure in which a reconnaissance mission over an enemy island goes wrong. It
includes an annotated Z80 assembly listing and an interactive browser for
exploring the engine and game data.

The annotated listing reassembles to 17,250 bytes that match the game region
extracted from a running Amstrad CPC snapshot.

Browse [SilentsongEQ/Espionage-Island-CPC][repository] on GitHub.

## Explore the project

- [`espionage.asm`](espionage.asm) is the annotated listing. Start at `INIT:`
  (`$5E2C`) to follow game startup, then explore the command parser, rule
  interpreter, and CPC firmware calls. The listing also labels room
  descriptions, objects, messages, and movement tables.
- [`Code Browser/`](Code%20Browser/) contains the interactive companion site.
  Clone or download the repository and open
  [`Code Browser/index.html`](Code%20Browser/index.html) in a web browser. Click
  a routine or data label, follow cross-references, or jump to an address using
  search or the memory map. The site works offline.

![Code browser showing the INIT routine](screenshots/code-browser.png)

## Credits

The original game was written by [Charles Cecil][charles-cecil] for
Artic Computing.\
The CPC version credits Dollarsoft for the 1985 conversion.\
The disassembly is by **ANDY PRICE**.

[repository]: https://github.com/SilentsongEQ/Espionage-Island-CPC
[charles-cecil]: https://en.wikipedia.org/wiki/Charles_Cecil
