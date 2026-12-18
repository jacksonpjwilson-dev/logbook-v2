# Bundled anatomy artwork and masks

Source: https://github.com/crmapache/js-rich-body-highlighter
Pinned revision: `107dafe86f91298d66a41ff1c7b7251b073983d8`.
MIT license, copyright 2026 js-rich-body-highlighter contributors; full notice in Anatomy-LICENSE.txt and bundled anatomy-license data asset.

The male front/rear light WebP base art is converted losslessly to PNG without replacing its illustration. Original authored male SVG paths are stored in anatomy-masks.dataset; offsets use the source conversion 25.4/96, view box 361.15625 × 541.8666667. Runtime rendering uses native SwiftUI paths and bundled images, with no JavaScript dependency or network request.

Front trapezius and front calf masks are excluded: back targets are posterior and calf targets must not color the anterior lower leg. Sixteen remaining masks cover fourteen stable region IDs. Biceps/chest/abs/quads are anterior; hamstrings/calves/glutes/back/triceps are posterior. Shoulders and forearms have both views. Secondary overlays use only matching exercise IDs in the existing catalog and exclude primary regions; unknown/custom IDs supply no invented secondary targets.

Reference concept art is styling guidance only and is not used as an anatomical source or functional background. Asset and mapping visual verification remains pending.

## December 18 matte treatment

`anatomy-matte-front/back` are AI-generated style edits made with the imagegen skill from the retained original licensed artwork. Original assets remain as alpha silhouettes so transparent matte figures and original independently controlled SVG region overlays retain registration. The source pose, no-guess metadata rules and all 14 region identities are unchanged. Original MIT notices remain bundled. Generated art is illustrative fitness anatomy, not diagnostic imagery. Visual overlay acceptance remains separate from metadata/path tests.
