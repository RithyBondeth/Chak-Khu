# Banknote photo guide

These photos teach the app to recognise money. The app can only learn what the photos show, so variety matters more than perfect pictures.

## Start with a small pilot

Do this before collecting everything. It shows whether the method works and takes far fewer photos.

| Folder | What | Photos |
| --- | --- | --- |
| `khr_1000`, `khr_5000`, `khr_10000`, `khr_20000` | 5 different notes of each value, 20 photos per note | 400 |
| `background` | 8 places with no banknote, 20 photos per place | 160 |

Never put the pilot model in an app for users. It knows four notes, so it may call any other note one of those four.

## The full collection

| Folder | What | Photos |
| --- | --- | --- |
| Each of the 20 banknote values | At least 10 different notes, 40 photos per note | 400–600 per value |
| `background` | At least 20 places, 75 photos per place | 1,500 |

- **Riel:** 50, 100, 200, 500, 1,000, 2,000, 5,000, 10,000, 15,000, 20,000, 30,000, 50,000, 100,000, 200,000
- **US dollars:** 1, 5, 10, 20, 50, 100

Include every design in use, old and new. The specification names two designs each for 50,000 and 100,000 riel, and both older and current US dollars.

Some riel notes are rare. Ask a bank or a collector, and never copy or print a note to fill a gap. Until a value has enough real notes, leave its folder out, and put some photos of it in `background/unsupported-notes` so that the app learns to stay silent.

## Three rules that matter most

1. **Use many different notes.** Ten notes with 40 photos each are much better than one note with 400. Each physical note gets its own folder, because the scripts test the model on notes it has never seen.
2. **Photograph every value in the same places.** If all the 1,000 riel photos are on a wooden table, the app learns "wooden table" instead of "1,000 riel". At each place, photograph several values, then the same place with no note.
3. **Never put one note in two folders.** This makes the test results look better than they are. Write the last digits of the serial number in the folder name so you can tell notes apart.

## Set up the phone

- Use the normal camera app at 1x zoom, with a 4:3 photo shape and no filters.
- Hold the phone **upright (portrait)**. The app uses the center square of the picture.
- Turn off location for the camera. The scripts remove it from their copies, but your originals keep it.
- Use two or more phones if you can, including a cheap Android phone.
- Copy the original files by cable or cloud drive. Messaging apps reduce the quality.

## Photos to take of each note

Take 20 photos of the front and 20 of the back. For the pilot, take 10 of each. Move the phone or the note between photos.

| Photos per side | How |
| --- | --- |
| 6 | Flat, whole note visible, turned a different way each time, including upside down |
| 4 | Held in one hand, with fingers covering a different part each time |
| 3 | Phone tilted to the left, right, and forward |
| 3 | Closer and further away, from filling the picture to about half its width |
| 4 | **Hard:** folded, crumpled, dim light, strong shade, glare, or slightly blurred |

People who cannot see the screen will not center the note, so include photos that are a little off to one side. At least a quarter of the note, and something that shows its value, must be visible. If you cannot tell the value yourself, delete the photo.

Use these kinds of light across the collection: midday sun, shade, indoor white light, warm bulbs, and a dim evening room.

Include clean, dirty, taped, and torn notes, but do not damage a note yourself.

## Background photos

These teach the app to stay silent. Take them the same way, with **no supported banknote** in the picture:

- Tables, tiled counters, woven mats, wood, floors, and market stalls
- Empty hands of different skin tones, clothing, bags, and open wallets
- Things that look like money: receipts, tickets, cards, leaflets, and product labels
- Notes the app does not support, such as baht, dong, and the 2 dollar note

## Name the folders

```text
photos/
  khr_1000/
    2016-serial-4821/       one folder for each physical note
      normal/               clear photos
      hard/                 folded, crumpled, dim, glare, or blurred
    worn-serial-0937/
      normal/
      hard/
  usd_20/
    2013-serial-7710/
      normal/
      hard/
  background/
    phsar-thmey-stall/      one folder for each place
      normal/
      hard/
```

Value folders must be named exactly `khr_<value>` or `usd_<value>`, without commas. Photo file names do not matter. JPEG, PNG, WebP, and iPhone HEIC photos all work.

## Privacy and permission

- Keep faces, bank cards, phone screens, and papers with names out of every photo.
- Ask before photographing at someone's stall or shop.
- Keep the photos private. Before publishing any of them, ask the National Bank of Cambodia what it allows for pictures of riel, and check the US rules for dollars.

## Check your photos

Run this after the first few notes, not only at the end:

```bash
uv run python prepare.py
```

It lists misnamed folders, broken or very small photos, and photos filed under two notes. It cannot tell whether a note is in the wrong value folder, so have a second person look through each folder.

## បញ្ជីពិនិត្យខ្លី (Khmer checklist)

*This translation is a draft and needs review by a fluent speaker.*

1. ប្រើក្រដាសប្រាក់ពិតខុសៗគ្នាយ៉ាងតិច 10 សន្លឹក សម្រាប់តម្លៃនីមួយៗ។
2. ដាក់រូបថតរបស់ក្រដាសប្រាក់មួយសន្លឹកៗក្នុងថតផ្សេងគ្នា។
3. ថតតម្លៃលុយទាំងអស់នៅកន្លែងដូចគ្នា រួចថតកន្លែងនោះដោយគ្មានលុយ។
4. កាន់ទូរស័ព្ទបញ្ឈរ ហើយកុំពង្រីករូបភាព។
5. ថតទាំងផ្នែកខាងមុខ និងខាងក្រោយ ដោយបង្វិលក្រដាសប្រាក់ទៅទិសផ្សេងៗ។
6. ថតទាំងពេលមានពន្លឺខ្លាំង ពន្លឺខ្សោយ ពេលបត់ និងពេលមានម្រាមដៃបាំងខ្លះ។
7. កុំថតជាប់មុខមនុស្ស កាតធនាគារ ឬឯកសារដែលមានឈ្មោះ។
8. ប្រសិនបើអ្នកមើលមិនដឹងថាជាលុយតម្លៃប៉ុន្មាន សូមលុបរូបនោះចោល។
