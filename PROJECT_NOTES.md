# PROJECT NOTES — "Love Is Reciprocal" (vertical cinematic short)

Status: **Stage 4 of 9: key visual previews waiting for approval.** Approved so far: all-illustrative imagery, hook C (philosophical). No voice or music yet.

---

## 1. Asset audit (workflow step 1)

| Material requested in the brief | Status | Notes |
|---|---|---|
| Source footage (4K) | **MISSING** | The repo holds only `index.html`, a page that embeds one YouTube link (`fWOu8OlP08Q`) about 80 times. It contains no footage, and I can't download, inspect or license a YouTube video from here. |
| Structure reference | **MISSING** | None supplied. |
| Motion / effects reference | **MISSING** | None supplied. |
| Brand identity / guidelines | **MISSING** | I'll use the fallback palette and fonts from the brief. |
| Licensed editorial photo of Statham & Huntington-Whiteley | **Not needed** (all-illustrative approved) | It needs a licence (Getty, Shutterstock Editorial, AP, etc.). I can't get one, and I won't use scraped images. |
| Narration audio | **MISSING** | It needs a TTS service (ElevenLabs or similar, original voice). None is set up in this environment yet. |
| Licensed music | **MISSING** | It needs a licensed library track (Artlist, Musicbed, Epidemic). |
| Narration script | ✅ Received | 137 words. At 130 wpm with the planned pauses, the voice runs about **68–72 s**. |
| Fonts | ✅ `assets/fonts/`: Cormorant Garamond and Inter, both SIL Open Font License, from github.com/google/fonts |
| Tools | ✅ ffmpeg, ffprobe, Python/PIL | These are enough for animatic stills, typography plates, captions, assembly, grading and loudness. |

I haven't reviewed any reference, because none was supplied.

---

## 2. Editorial accuracy check (section 12)

| Claim in the original script | Finding | Decision |
|---|---|---|
| Rosie Huntington-Whiteley "revealed in an interview" the lunch/dinner, tickets/popcorn, shoes/shirt routine | **Not verifiable.** There's no trace of it in her known interviews (Elle, Self, Hello!). It circulates as an unattributed viral caption. | **No attribution.** The principle is narrated without a name, which your rewritten narration already does. |
| "Treat your partner like a king… queen" quote | Same viral caption, also unsourced. | Kept as an unattributed principle ("treated like royalty"). |
| Jason Statham saying women's sacrifices can never be repaid | Not verifiable. | **Removed.** |
| "Childbirth is the second most intense pain, only losing to being burned alive" | **False as a medical fact.** Pain can't be ranked like this (there's no "del" unit; see Snopes and Africa Check). | **Removed.** |

Result: the cut uses **your rewritten narration (137 words) only.** It never states or implies that the couple said these things. If editorial photos of the couple are licensed, they may appear only as an opening "inspiration" image, with no quote marks and no "she said". I recommend an all-illustrative cut instead (see Decision A below).

---

## 3. Timestamped beat sheet (narration-led, about 70 s, 9:16, 1080×1920 at 25 or 24 fps native)

Palette: Obsidian `#0B0B0D` · Charcoal `#1C1C20` · Ivory `#F5F1E8` · Champagne `#C6A46A` (gold for keywords only).
Type: statements in Cormorant Garamond Semibold; captions in Inter Semibold, 2–4 words per line, ivory, centred at about 62–68% of frame height (clear of the bottom 20% and the right-side UI strip).

| # | Time | Narration | Picture | Motion / transition | Type | Sound |
|---|---|---|---|---|---|---|
| 0 | 0.0–4.0 | *(hook, see section 4)* | Hook plate | Slow 3% push-in | **LOVE IS RECIPROCAL.** | Low piano note, room tone |
| 1 | 4.0–8.6 | "The secret to a lasting relationship / isn't found in grand gestures." | Wide, dim: a couple's silhouettes at a window at dusk, backs to camera | Locked shot, then 2% push-in | Captions; "grand gestures" in ivory | Piano motif begins |
| 2 | 8.6–11.2 | "It's found in the little things." | Macro: two coffee cups set down side by side | Match-cut on the cup's circle | **little things** in gold | Soft cup touch; 0.4 s pause after the line |
| 3 | 11.2–14.4 | "If he pays for lunch," | Hand slides a card onto a restaurant bill tray, warm daylight | Cut on action | Captions | Restaurant air (very low) |
| 4 | 14.4–17.6 | "she prepares a special dinner." | Candle being lit over a set table at home; pan in a warm kitchen | Match-cut: bill tray → plate | Captions | Match flick, simmer |
| 5 | 17.6–20.6 | "If he buys the movie tickets," | Two tickets in a hand, cinema marquee bokeh | Push-in 2% | Captions | Distant cinema hum |
| 6 | 20.6–23.4 | "she buys the popcorn." | Popcorn handed across a dark cinema row, screen glow on faces (no recognisable faces) | Cut on hand movement | Captions | Soft rustle |
| 7 | 23.4–26.8 | "If he surprises her with a pair of shoes," | Tissue paper opening on a shoe box, ivory light | Top-down, slow tilt | Captions | Paper texture |
| 8 | 26.8–30.0 | "she surprises him with a thoughtful gift." | Mirror composition: a small wrapped box slid across a table the other way | **Symmetrical match** of shot 7 | Captions | — |
| 9 | 30.0–34.0 | "When he has a difficult day, / she becomes his peace." | Man sitting on the bed edge at night; her hand rests on his shoulder | Hold, no motion (lets it breathe) | **peace** in gold | Music thins out |
| 10 | 34.0–38.6 | "And when life becomes difficult for her, / he becomes her strength." | Reverse: she sits by a rain-streaked window; he hands her tea and sits beside her | Same framing reversed (visual rhyme with 9) | **strength** in gold | Sub-bass swell 0.3 dB |
| 11 | 38.6–42.0 | "That is what reciprocity looks like." | Perfectly symmetrical top-down: two hands meeting at the centre of a table | Centred, 1.5% push | **RECIPROCITY** (Cormorant, full-width statement, 1.2 s) | Low soft impact |
| 12 | 42.0–45.0 | "Love is not about keeping score." | Abandoned scorecard / chess pieces pushed aside, shallow focus | Rack focus | "keeping score" | 0.5 s pause |
| 13 | 45.0–50.0 | "It's about two people choosing to show up for each other, / every single day." | Montage of 3 morning details: door held open, coat handed over, keys left in the bowl (about 1.6 s each) | Invisible cuts on movement | **every single day** | Strings come in |
| 14 | 50.0–52.6 | "If you want loyalty, be loyal." | Couple walking at night, matched stride, from behind | Tracking | **LOYALTY** in gold | — |
| 15 | 52.6–55.2 | "If you want respect, give respect." | Chair pulled out; she nods, he sits after her | Cut on action | **RESPECT** in gold | — |
| 16 | 55.2–60.4 | "If you want to be treated like royalty, / learn to treat your partner the same way." | Low-angle, dignified: two figures standing in a doorway with warm backlight | Slow 2% push-in | "the same way" | Music builds |
| 17 | 60.4–63.6 | "Because real love is not one-sided." | Single empty chair, then pull out to reveal the second chair | Lateral reveal | "not one-sided" | Music drops to piano |
| 18 | 63.6–67.6 | "It is reciprocal." | **End card:** two silhouettes facing each other in perfect symmetry, obsidian ground | Fade-down to static | **IT IS RECIPROCAL.** (Cormorant; gold rule) | Final piano note; hold **0.4 s** after the last word, then cut |

Pacing: every shot runs 2.6–5.2 s. Beats 9, 10 and 18 are deliberately long so they can breathe. Typography moments are limited to 4 (hook, RECIPROCITY, loyalty/respect, end card).

---

## 4. Three interchangeable 4-second hooks

All three end on the same frame (black, ivory statement), so any one drops in at 0.0–4.0.

| Variant | 0.0–1.5 s | 1.5–4.0 s | On-screen text |
|---|---|---|---|
| **A: Emotional** | Close-up: two hands about to touch on a table, warm light | Fingers meet; frame dims to obsidian | "Love isn't grand gestures." → **LOVE IS RECIPROCAL.** |
| **B: Curiosity** | Black frame, ivory serif: "The secret to a relationship that lasts…" | Match-cut to the coffee-cup macro | "…isn't what you think." → **LOVE IS RECIPROCAL.** |
| **C: Philosophical** | Static symmetrical shot: two chairs facing each other | Slow push-in | "What you give is what you build." → **LOVE IS RECIPROCAL.** |

The hook carries the text, so it works without sound. No logo, no intro animation.

---

## 5. Audio spec

- Voice: original synthetic male voice (no cloning or imitation of any real person). Deep, warm, neutral American, about 130 wpm, pauses as marked above. Delivered as 48 kHz / 24-bit WAV.
- Chain: HPF 70 Hz → gentle de-ess → 2:1 compression → no reverb.
- Music: licensed piano/strings bed sitting −18 to −22 dB under the voice, with a sidechain dip on speech.
- Master: **−14 LUFS integrated, −1 dBTP**, measured with ffmpeg `loudnorm` two-pass.

## 6. Export spec

H.264 High, 1080×1920, native fps, CRF 16 / about 20 Mbps VBR, BT.709, AAC 320 kbps 48 kHz, `+faststart`. Plus a ProRes 422 HQ mezzanine if needed.

---

## 7. Decisions needed from you before step 4 (key visual previews)

- ~~**A. Imagery source.**~~ **Decided: all-illustrative.** (1) All-illustrative B-roll: real stock that you licence, or AI-generated shots clearly labelled as illustrative, with no celebrity likeness. *Recommended, because the attribution can't be verified.* (2) Add a licensed editorial photo of the couple for the opening only.
- **B. Footage.** Upload the actual clips (or give stock IDs) into the repo, e.g. `footage/`. The YouTube link in `index.html` isn't usable source material.
- **C. Voice.** Pick the TTS service you want (e.g. ElevenLabs with an original "designed" voice), or upload a recorded VO. I'll need the API key through the environment's credential form, not in chat.
- **D. Music.** Upload a licensed track, or name the library.
- ~~**E. Hook.**~~ **Decided: C (philosophical).**

## 8. Key visual previews (stage 4)

Rendered by `tools/render_previews.py` into `previews/`. The script is reproducible and contains no photos or likenesses.

| File | Beat | What it locks |
|---|---|---|
| `K1_hook_C_open.png` | 0 (0.0–1.5 s) | Recurring motif: **two empty chairs facing each other** in a warm pool of light. Serif hook line. |
| `K2_hook_C_title.png` | 0 (2.6–4.0 s) | Title lock-up: "LOVE IS" in ivory, "RECIPROCAL." in champagne, gold rule; picture dimmed 45%. |
| `K3_caption_style.png` / `K3b_caption_safe_zones.png` | 2 | Inter SemiBold 54 px, 2 lines, baseline at 71.5% of height, gold keyword. K3b shows it clears the bottom 20% and the right UI strip. |
| `K4_reciprocity_title.png` | 11 | Full-frame typography moment, tracked caps. |
| `K5_end_card.png` | 18 | End card reuses the hook frame, so the story closes where it opened. |
| `hook_C_animatic.mp4` | 0 | 4.0 s, 1080×1920, 25 fps. 3% eased push-in; line fades in at 0.15–0.6 s and out at 1.45–1.85 s; picture dims at 1.9–2.7 s; title fades in at 2.55–3.05 s. Only one element moves at a time. |

Design decision: the chairs motif appears at the hook (beat 0), the "not one-sided" empty-chair reveal (beat 17) and the end card (beat 18). That gives the piece a visual thesis instead of a stock montage. Beats 1–16 still need illustrative B-roll: licensed stock, or AI-generated shots clearly labelled as illustrative, with no celebrity likeness.

QC on the previews: v1 had the title colliding with the chair backs and the floor line running through the captions. Both are fixed in v2 (title at 27% of height, captions at 71.5%).

## 9. Revision history

| Date | Rev | Change |
|---|---|---|
| 2026-12-20 | 0.1 | Asset audit, fact-check, beat sheet, hooks, audio/export specs. Celebrity attribution and childbirth-pain claim removed. |
| 2026-12-20 | 0.2 | Decisions: all-illustrative, hook C. Fonts added. Key visual previews K1–K5 and hook animatic rendered; v2 fixes title/chair collision and caption/floor-line overlap. |
