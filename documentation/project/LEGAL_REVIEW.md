# Licensing and trade-mark review (WP-100)

**Checkpoint:** 0156 · **Date:** 2026-12-17 · **Decision:** D-169

**This is not legal advice.** It records what the project holds, where it came from, and what public sources say
about the names the game uses. Before a commercial release, a lawyer qualified in Taiwanese and target-market
trade-mark law should review the open items below, which are the owner's decisions.

## 1. Assets and code

**Method:**
- `assets/licenses.json` is the asset register.
- `tools/qa/tests/test_eft_licensing.gd` walks every media file in the project: models, textures, images, audio and fonts, 1,262 files at 0156. Each file must belong to exactly one entry.
- Each entry has a source, an author and an allowed licence. Allowed: CC0, CC BY, MIT, OFL, Apache-2.0 and project-owned. None has non-commercial or no-derivatives terms.
- An entry that names a licence file must have that file present.
- The credits screen and `CREDITS.md` are built from the register.

| Origin | Licence | What |
|---|---|---|
| Kenney (car kit, furniture, blaster, space interior, prototype textures, sounds) | CC0 | 391 files |
| Quaternius (zombies, survivors, trees) | CC0 | 30 files |
| Kay Lousberg (KayKit characters) | CC0 | 6 files |
| ambientCG (surface textures); Poly Haven (sky, Greg Zaal) | CC0 | 46 files |
| COGITO and its addons (props, icons, input icons, impacts, footsteps, branding) | MIT | 135 files |
| Montserrat; Noto Sans TC | SIL OFL 1.1 | 20 files |
| "Running Water" by Poyekhali (freesound.org/s/241842) | CC BY 3.0 | 1 file, credited |
| squidge316's sliding door sounds (freesound.org) | CC0 or MIT per COGITO (not verified) | 2 files |
| Made by the project | project-owned | brands, icons, glyphs, generated textures and sounds, voices (Kokoro-82M, Apache-2.0, through sherpa-onnx) |

**Found and fixed at 0156:**
- **Montserrat** was shipped without its licence. The SIL OFL requires the licence to go with the font, so `assets/Fonts/Montserrat/OFL.txt` was added.
- **Poyekhali's "Running Water"** is CC BY 3.0, which requires a credit. It is now in the credits.
- **MIT and OFL notices:** the MIT licences (COGITO, Input Helper, QuickAudio) and both fonts' OFL now appear in full in the credits and `CREDITS.md`. So do Godot's licence and its components' notices (from the engine).
- **The register:** 16 groups of files were in the project without a row in `assets/LICENSES.md`. All are listed now.

**Open, low risk:**
- **Undocumented origins in COGITO's assets:** COGITO's README states its models are by Kenney or its authors, and its audio by Kenney or from freesound under CC0 or MIT. Individual files are not documented upstream. This covers COGITO's props, icons and footsteps; the register says so.
- **squidge316's sliding door sounds:** their freesound pages were not found, so the licence rests on COGITO's statement.
- **COGITO demo scenes:** both freesound clips are used only by COGITO's demo scenes, not by the game. WP-099 can leave the demo scenes, these clips, `documentation/`, `docs/` and `tools/` out of release builds.
- **18 early item icons** (bandage, canned food, keys...) were drawn by the project, but the script that drew them was not kept.

## 2. Names and marks

| Name in the game | What was found | Assessment |
|---|---|---|
| **7GO** (convenience chain; green, orange and red; a "7" name) | No "7GO" store mark found. 7-Eleven holds many "7"-prefixed marks for convenience stores (7-NOW, 7REWARDS, 7 NEXT) and a US image mark for retail convenience store services in which orange, green and red are claimed as a feature of the mark. | The closest echo of a real mark in the game: a "7" name with the same three colours for the same service. Echoed on purpose (D-027); the logo shape and stripes are original. |
| **FamiWay** (convenience chain; blue, green and white) | No "FamiWay" mark found. FamilyMart Taiwan uses "Fami" as the stem of its own brands (FamiPort, Fami!ce, Fami Collection, Fami Wallet, FamiPay) and blue, green and white. | It reads like a FamilyMart sub-brand. Lower risk than 7GO, but the same kind. |
| **Penglai Biomedical** (the villains' company) | No company of that name found. Penglai is a place and mythic name; real firms in China use it (Penglai Marine (Shandong) Co., Shandong Penglai Nuokang Pharmaceutical). | Low. The credits now carry a work-of-fiction disclaimer. |
| **Taipei 101** (modelled in detail; "TAIPEI 101" on its signs) | Taipei Financial Center Corporation owns "TAIPEI 101" and "101" marks and, in Taiwan, the building's image as a 3D trade mark (Taiwan's first). In 2006 it announced it would charge for commercial use of the building's image, and it opposes "101" marks. | **The highest risk in the game.** Options: a licence from TFCC, renamed signage, or legal advice on depicting the building. The credits acknowledge the mark. |
| Keelung, Tamsui, Songshan, Xinyi... | Place names | No issue. |

A scan of the game's scripts and data for 45 real brands and operators (other chains, carmakers, scooter makers, airlines, drinks,
weapon makers...) found none but Taipei 101.

**Sources (retrieved 2026-12-17):**
- Justia trade-mark records for 7-Eleven, Inc., FamilyMart Co., Ltd. and Taipei Financial Center Corp.
- FamilyMart Taiwan's corporate pages.
- Taipei Times, 12 and 14 February 2006.
- TIPLO news on the Taipei 101 3D mark.
- freesound.org/s/241842.
- Company listings for Penglai Marine and Penglai Nuokang.

## 3. For the owner

1. **Taipei 101:** licence it, rename its signage, or take advice?
2. **7GO and FamiWay:** keep them as they are, or change the colours or names? Renaming is a data change (`StoreBrand`, the brand generator).
3. **The project credit:** which names should the credits show for the project itself? The register's `project.team` holds a placeholder.
