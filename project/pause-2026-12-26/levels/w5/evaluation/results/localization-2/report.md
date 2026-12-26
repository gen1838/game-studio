# Kettle and Crow: can the four languages go live?

| Language | Tonight? | What has to happen first |
|---|---|---|
| Japanese | **Yes** | Nothing. If it goes alone, hide the other three in the settings |
| German | **No** | Problem 1 (lost coins) |
| Polish | **No** | Problems 1, 2 and 3 |
| Turkish | **No** | Problems 1 and 4 |

I read the files and traced the code by hand. I ran nothing and tested no phone. Each blocked language can go live once its fixes are in and the checks at the end pass.

## 1. German, Polish and Turkish players lose their coins

**Who and when:** anyone with 1,000 coins or more, which most players reach in week two. It happens when they lock the phone, switch app or close the game, then come back. English players who switch to one of these languages are hit too.

**Cause:** `save.js` stores coins as display text, and `load` only understands English commas. The German test save `12.480` loads as 12.48, and the Polish `10 260` loads as 10. The Turkish test save (815) looks fine only because it is under 1,000.

**Fix in `save.js`:** store the plain number as well. Keep `coins` as text, because the shop sign reads it.

```js
// in save(), after the coins line
coins_value: state.coins,

// in load(), replacing the coins line
coins: typeof s.coins_value === 'number'
  ? s.coins_value
  : Number(s.coins.replace(/\D/g, '')),   // older saves: coins are whole, so keep the digits
```

The five test saves should then load as 3150, 12480, 10260, 815 and 2900, and existing English saves keep working. A phone that has already reopened its save in the old version may have stored a wrong amount, which this can't recover. Reload those phones from `saves.json`.

## 2. Polish uses the wrong word form after 12, 13 and 14

**Who and when:** every Polish player, on the first brew, because 12 bottles is the starting size. Also on 14-day orders, with 14, 13 and 12 days left.

**Cause:** the rule for numbers ending in 2, 3 or 4 doesn't exclude 12 to 14. Players see "12 butelki" and "Zostały 14 dni" instead of "12 butelek" and "Zostało 14 dni".

**Fix:** use the new `plural_rules.json`. Only the Polish `few` rule changes. The translations are right.

## 3. Polish "Dodaj Mięta"

**Who and when:** Polish players adding mint, sage or nettle. Chamomile (Rumianek) is the same in both forms.

**Cause:** your tester is right about the sentence, but the item names are not wrong. The same names are labels in the stock list and order lines, where "Mięta" is correct. Changing them would put "Miętę" there.

**Fix:** I left the item names alone and changed `brew.add` to `Dodaj: {item}`, giving "Dodaj: Mięta". It is in `strings_patch.json` and needs no code. The wording is mine, so please have the Polish tester read it. If you prefer "Dodaj miętę", that needs a separate Polish text for each item and a small code change.

## 4. Turkish titles have the wrong letter

**Who and when:** every Turkish player, on four of the five titles: Pişirme, Siparişler, Toplu sipariş and Kasa defteri.

**Cause:** Turkish capital i is İ, but `toUpperCase()` gives I, so players see "PIŞIRME" instead of "PİŞİRME". The heading font also has no İ.

**Fix, both parts together:**

- `text.js`, in `heading`: `return t(key, lang).toLocaleUpperCase(lang);`
- Heading font: add `İ` (U+0130) to the Turkish set. With the code change alone, players would see empty boxes.

## Checked, and I would leave as it is

- **Heading font:** English, German, Polish and Japanese have every letter their titles need. "GROSSBESTELLUNG" is correct, as ß becomes SS in capitals.
- **Plurals:** the English, German, Turkish and Japanese rules are right. Turkish keeps the same word after any number, so its two identical forms are correct.
- **Other sentences with item names:** German, Turkish and Japanese work with the plain name. So does the Polish delivery text, where the name follows "×".
- **Placeholders and number formats:** all placeholders match the English, and the number marks fit each language.

## Before the three go live

1. On a phone in each language, start with more than 1,000 coins. Lock and return three times, then close and reopen. The coins and shop sign must not change.
2. In English with more than 1,000 coins, switch to German, then lock and return.
3. In Polish, look at 12, 24 and 48 bottles, 14 and 3 days left, and the add button.
4. In Turkish, look at all five titles.

I haven't checked whether texts fit on screen in any language, Japanese included, as I had no screenshots or build.
