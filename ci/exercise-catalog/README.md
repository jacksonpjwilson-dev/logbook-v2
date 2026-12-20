# Exercise catalog provenance and reproduction

This checkpoint preserves the 158 existing `builtin-*` identities and adds 203 selected practical movements (`catalog-v2-*`). IDs come from an immutable source identity, not row order. Aliases are searchable fields and are never counted as exercises. Existing named machine variants are retained for historical identity; no new left/right or synonym-only entries were seeded to inflate the count. There are **361 catalog entries**. Personal definitions, plans, active and completed snapshots are preserved by the versioned merge; custom same-name definitions take precedence.

## Data

The additions use **JSON only** from [free-exercise-db](https://github.com/yuhonas/free-exercise-db/tree/a304abf2afcf2d2e89db658431f2a1ae52b5ebf1), whose README explicitly dedicates exercise JSON under The Unlicense, adapted from wrkout/exercises.json. Snapshot SHA-256 and immutable IDs are in `selection.json`. **Its images are excluded**: upstream explicitly says their ownership is unresolved. We did not download or bundle them, including copies attributed to that dataset in other catalogs.

`overrides.json` records scoped name, equipment, tracking and anatomical corrections. Primary arrays are retained as structured metadata and copied to planned/active exercise rows; secondary metadata is also snapshotted. Unsupported anatomical regions such as adductors/serratus remain correctly named in text and do not guess an unrelated mask. Band-only movements use repetitions; holds, stretches/cardio use duration; weighted movements use weight/reps. These are logging parameters, not prescribed loads or medical advice. Full supplied technique notes remain available through an explicit disclosure, without pushing basic metadata and Add controls offscreen.

To reproduce candidates, download only the pinned `dist/exercises.json`, verify its configured hash, and run:

```sh
python3 ci/exercise-catalog/build.py /path/to/pinned-exercises.json --output /tmp/catalog-additions.json
```

The script deliberately outputs additions only; it does not automatically replace the canonical catalog or personal data. Review overrides/duplicates before a future merge.

## Demonstration media

**30 of 361 entries have reviewed demonstrations, 59 source position images; 331 are missing.** This does not satisfy universal image coverage. The UI explicitly says when a demonstration is unavailable. No generic body, unrelated photograph, reused thumbnail with a false exercise label, or network-only placeholder is substituted. See `coverage.csv` for every identity and gap.

Image-specific provenance, source author, declared license, original URL, downloaded thumbnail URL and byte hash are recorded in `media-review.json`. Selected authors are **Everkinetic**, **cshep442**, and **utkb**, obtained through the official wger image API. Their declared licenses are [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) or [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); the applicable license remains attached to each image, not to application code. Attribution and license links are exposed in exercise detail. These are source works/official thumbnails copied byte-for-byte, without removing credit marks or redrawing anatomy. App layout supplies a white image canvas for legibility; it does not alter source pixels.

All 46 initial candidates and 66 paired-position images were inspected. Rejected candidates include leg-curl/hip-thrust labels attached to leg-extension images, watermarked third-party diagrams with uncertain attribution, ambiguous fly motion and bilateral imagery labeled as a one-arm exercise. Three labeled contact sheets and review originals remain in ignored QA artifacts/temporary research cache. A normal bent-over row pair is correctly assigned to the existing Barbell row identity, not rear-delt-specific data. The isometric plank uses one image rather than pretending two identical holds are motion phases.

To restore the already-reviewed images from the documented URL cache, pass a directory containing their recorded `filename` files to:

```sh
python3 ci/exercise-catalog/bundle-media.py /path/to/reviewed-cache
```

The script verifies hashes, authors, license IDs and actual PNG/JPEG signatures, then copies original bytes. Several `.png` download URLs return JPEG; the bundled extension follows actual content. Assets total about **2.8 MiB** and work offline. It never searches for or substitutes other images.

The blocker to full image coverage is a complete, trustworthy, exercise-matched licensed collection. Public API availability is not evidence of correct labels or ownership; rejected media was not used merely to raise coverage. More original or specifically licensed art is needed for the 331 listed gaps. No paid service was introduced.

## Verification boundary

`coverage.csv` is source coverage, not proof of app rendering or a medical/anatomical review certification. Runtime asset checks, targeted Library and plan flows, two-size screenshots and final package regressions are recorded separately in QA. Full 14-theme work remains a separate checkpoint. Do not label all exercises illustrated or the full handoff complete based on catalog count or compilation.
