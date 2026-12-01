# Prius Gen 2 Battery Pack

Lithium-ion replacement battery pack for the 2004 Toyota Prius (Gen 2, NHW20), built from
Samsung SDI INR21700-50S cells and developed in stages.

Baseline under evaluation: 14 modules of 4S5P (56S5P, 201.6 V nominal, 235 V full, 25 Ah, 5.0 kWh),
with the car's regen held to what the cells are rated for by a CAN gateway on the OEM battery ECU.

## Website

**https://1rdscorp.github.io/Prius-Gen-2-Battery-Pack/**

The build guide: design, drawings, parts list, build steps to tick off, testing and safety. The
source is [index.html](index.html), a single file served by GitHub Pages.

## Prius Pack Lab

Interactive 3D model of the pack: build a configuration, run a drive cycle, and check it against
the cell and car limits.

**Run it: https://1rdscorp.github.io/Prius-Gen-2-Battery-Pack/lab/prius-pack-lab.html**

Use a desktop browser. The page needs an internet connection to load its 3D library. It is
served from this repository by GitHub Pages, so it updates when `main` changes. The source is
[lab/prius-pack-lab.html](lab/prius-pack-lab.html), a single file that also runs if you download
it and open it from disk.

It is a first-order model on assumed values, not a substitute for the bench tests.

## Documents

| Document | Purpose |
|---|---|
| [docs/DEVELOPMENT_PLAN.md](docs/DEVELOPMENT_PLAN.md) | Requirements review, sizing, architecture, stages, missing items, open questions, risks |
| [docs/STAGE1_TEST_PROCEDURE.md](docs/STAGE1_TEST_PROCEDURE.md) | Step-by-step bench procedure for cells and the first module |
| [docs/PRIOR_WORK.md](docs/PRIOR_WORK.md) | What others have built, documented CAN messages, reported failures, with sources |
| [lab/prius-pack-lab.html](lab/prius-pack-lab.html) | Interactive 3D pack model: build a configuration, run a drive cycle, check it against the cell and car limits. A first-order model, not a substitute for the bench tests |
| [docs/PROJECT_PROMPT.md](docs/PROJECT_PROMPT.md) | Reusable prompt that carries the project context into later sessions |

## Status

Stage 1 not started. Nothing in this repository has been tested yet.
