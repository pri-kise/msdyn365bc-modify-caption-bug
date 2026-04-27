# BC Bug: `modify()` caption translation ignored for cross-app extension fields

## Summary

When App B uses `modify()` to change the caption of a field that was introduced by App A (a cross-app extension field), the translated caption provided by App B is ignored at runtime. BC falls back to the translation from App A instead.

This does **not** happen when:

- The field being modified is a **base application field** (e.g. `"No."` on the Item table)
- The field being modified is defined **within the same app** that does the `modify()`

## Repository structure

| Project | Purpose |
|---------|---------|
| `App1` | Adds field `PTE_A External Item No.` to the Item table via table extension. Also adds it to the Item Card page. |
| `App2` | Depends on App1. Uses `modify("PTE_A External Item No.")` to rename the caption to `Endcustomer Item No.`. Also modifies the base field `"No."` caption to `Article No.` as a control case. |

## Captions defined

| Field | Defined in | EN caption (original) | EN caption (after modify in App2) |
|-------|-----------|----------------------|----------------------------------|
| `No.` | Base app | `No.` | `Article No.` ✅ |
| `PTE_B Description 3` | App2 | `Description 3` | *(not modified)* |
| `PTE_A External Item No.` | App1 | `External Item No.` | `Endcustomer Item No.` |

## Translation (de-DE)

| Field | App1 translation | App2 translation |
|-------|-----------------|-----------------|
| `PTE_A External Item No.` caption | `Externe Artikelnr.` | `Endkundenartikelnr.` |
| `No.` caption | *(base app)* | `Artikelnr.` |

## Expected behavior

On the Item Card with language set to **de-DE**, the field formerly known as `PTE_A External Item No.` should display the caption provided by App2: **`Endkundenartikelnr.`**

## Actual behavior (bug)

| Language | Caption shown | Expected |
|----------|--------------|----------|
| `en-US` | `Endcustomer Item No.` ✅ | `Endcustomer Item No.` |
| `de-DE` | `Externe Artikelnr.` ❌ | `Endkundenartikelnr.` |

In `de-DE`, BC ignores the translation entry from App2's XLF (`Endkundenartikelnr.`) and falls back to App1's translation (`Externe Artikelnr.`).

The translation unit in App2's de-DE XLF that is being ignored:

```xml
<trans-unit id="TableExtension 3449372415 - Change 200884220 - Property 2879900210" ...>
  <source>Endcustomer Item No.</source>
  <target state="translated">Endkundenartikelnr.</target>
  <note from="Xliff Generator" ...>
    TableExtension PTE_B Item Ext. App2 - Change PTE_A External Item No. - Property Caption
  </note>
</trans-unit>
```

## Steps to reproduce

1. Publish **App1**, then **App2** to a BC environment.
2. Set the user language to **German (de-DE)**.
3. Open the **Item Card** for any item.
4. Observe the label of the `PTE_A External Item No.` field — it reads **`Externe Artikelnr.`** instead of **`Endkundenartikelnr.`**.
5. Switch the user language back to **English (en-US)** — the label correctly reads **`Endcustomer Item No.`**.

## Workaround example — page-level caption override

A second field, `PTE_A External Item No. 2`, is included to test the workaround mentioned in [microsoft/AL#5429](https://github.com/microsoft/AL/issues/5429): overriding the caption in the **page extension** instead of (or in addition to) the table extension.

App2 modifies both levels for this field:

```al
// Table extension — same bug case as field 1
modify("PTE_A External Item No. 2")
{
    Caption = 'Wholesale No.';
}
```

```al
// Page extension — workaround: caption override on the page control
modify("PTE_A External Item No. 2")
{
    Caption = 'Wholesale No.';
    Importance = Promoted;
}
```

App2's de-DE XLF contains a translation entry for each level: `Großhandelnr.`

| Level | Trans-unit note | Expected de-DE |
|-------|----------------|---------------|
| Table `Change` | `TableExtension PTE_B Item Ext. App2 - Change PTE_A External Item No. 2 - Property Caption` | `Großhandelnr.` — *may still be ignored (bug)* |
| Page `Change` | `PageExtension PTE_B Item Card Ext. App2 - Change PTE_A External Item No. 2 - Property Caption` | `Großhandelnr.` — *expected to work (workaround)* |

**Expected outcome on Item Card (de-DE):**

| Field | en-US caption | de-DE expected | Bug/Workaround |
|-------|--------------|---------------|---------------|
| `PTE_A External Item No.` | `Endcustomer Item No.` | `Endkundenartikelnr.` | ❌ bug — shows `Externe Artikelnr.` |
| `PTE_A External Item No. 2` | `Wholesale No.` | `Großhandelnr.` | ✅ workaround — page caption override should win |

## Control cases (working correctly)

- The base field `"No."` modified by App2 shows `Artikelnr.` in de-DE ✅
- App2's own field `PTE_B Description 3` shows `Beschreibung 3` in de-DE ✅

The bug is isolated to **`modify()` on a field introduced by a different extension app**, where only the translation of the defining app is applied, not the translation of the modifying app.

## Additional information

### Related GitHub issue: [microsoft/AL#5429 — Modify Caption in TableExtension](https://github.com/microsoft/AL/issues/5429)

This issue was first reported in November 2019 and is still open (labeled **bug**). Key findings from the thread:

- Microsoft confirmed a fix was shipped in **BC 15.2**, but the issue **resurfaced in 17.2** and apparently again in later versions.
- A comment from **October 2025** by [@stephanweidmann](https://github.com/stephanweidmann) explicitly describes the gap relevant to this repo:
  > *"If there is App A (not the base app) and you try modifying the field caption in a table extension in App B, the modified caption is not shown."*
  This is exactly the scenario reproduced here.
- Microsoft explained the root cause: a `Caption = 'text'` property (without `CaptionML`) is treated as **en-US only**. When the user's active language is something other than en-US, BC's translation precedence rules cause the translation from the **defining app** (App1/de-DE) to win over the plain en-US caption string set in the **modifying app** (App2). This is why the bug only manifests for non-en-US languages.
- Microsoft stated the behaviour is *"as intended"*, but acknowledged it is not intuitive and committed to documenting the precedence rules.

### Known workarounds

1. **Override `Caption` in a page extension** — adding a `modify()` on the page field control in App2's page extension with the desired caption is reported to work in some cases.
2. **Use `CaptionML`** — explicitly specifying all required language codes in `CaptionML` bypasses the fallback/precedence logic, e.g.:
   ```al
   modify("PTE_A External Item No.")
   {
       CaptionML = ENU = 'Endcustomer Item No.', DEU = 'Endkundenartikelnr.';
   }
   ```
