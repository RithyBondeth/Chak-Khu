export type Locale = "en" | "km";

const en = {
  skipToContent: "Skip to main content",
  languageSwitch: "ភាសាខ្មែរ",
  useLight: "Use light colors",
  useDark: "Use dark colors",
  nav: {
    label: "Main",
    menu: "Menu",
    close: "Close",
    links: {
      medicine: "Medicine",
      touch: "Touch",
      privacy: "Privacy",
      progress: "Progress",
      help: "Help build it",
    },
  },
  hero: {
    title: "Know your money. Read your medicine. On your own.",
    lead: "Chak-Khu (ចក្ខុ) is a free app for blind and low-vision people in Cambodia. Point a phone at a banknote or a medicine box, and it will speak. No internet needed.",
    status:
      "Still being built. The app cannot recognise banknotes or read medicine labels yet.",
    primary: "Help build it",
    secondary: "See the code",
    demoTitle: "Choose a banknote to see how it will work",
    demoNote: "A demonstration with drawn notes.",
    says: "The app will say",
    listen: "Hear it",
    notes: {
      riel1000: { value: "1,000", unit: "riel" },
      riel20000: { value: "20,000", unit: "riel" },
      riel50000: { value: "50,000", unit: "riel" },
      dollar20: { value: "20", unit: "dollars" },
    },
  },
  medicine: {
    title: "The most important words come first",
    lead: "A medicine box is covered in small print. Chak-Khu will read it in the order that keeps you safe.",
    boxLabel:
      "Drawing of a medicine box: Paracetamol, 500 mg, expires March 2028.",
    steps: [
      { title: "The name", says: "Paracetamol", text: "First, which medicine you are holding." },
      { title: "The strength", says: "500 milligrams", text: "Next, how strong each tablet is." },
      {
        title: "The expiry date",
        says: "Expires March 2028",
        text: "You get a warning if it has expired, or will within 30 days.",
      },
      {
        title: "Everything else",
        says: "Full label",
        text: "Then the rest of the label, one sentence at a time. Stop whenever you like.",
      },
    ],
    unsure:
      "If the photo is too blurry, the app asks you to try again. It never guesses a dose.",
  },
  touch: {
    title: "Count your cash without a sound",
    lead: "Each kind of note has its own vibration, so you can check your change in a busy market and keep it private.",
    hint: "Choose one to play it. You will hear a low hum, and some phones will vibrate too.",
    slow: "The line moves slower than the real vibration.",
    played: "Played",
    patterns: {
      small: { name: "Small riel notes", range: "50 to 2,000 riel", feel: "One short pulse" },
      medium: { name: "Medium riel notes", range: "5,000 to 20,000 riel", feel: "Two short pulses" },
      large: { name: "Large riel notes", range: "30,000 to 200,000 riel", feel: "Three short pulses" },
      dollar: { name: "US dollars", range: "1 to 100 dollars", feel: "One long, one short" },
      warning: { name: "Warning", range: "Blurry label or expired medicine", feel: "Three quick buzzes" },
      ready: { name: "Ready", range: "The app is ready or has changed mode", feel: "One tiny tick" },
    },
  },
  gestures: {
    title: "No buttons to hunt for",
    lead: "The whole screen is the control.",
    items: {
      swipe: { title: "Swipe left or right", text: "Move between money, medicine, and history" },
      tap: { title: "Tap once", text: "Scan a medicine label" },
      double: { title: "Tap twice", text: "Hear the last result again" },
      three: { title: "Tap with three fingers", text: "Switch to vibration only" },
      volume: { title: "Press a volume button", text: "Take a photo, or pause the voice" },
    },
  },
  privacy: {
    title: "It all stays on the phone",
    lead: "What you buy, earn, and take for your health is your business.",
    facts: [
      { figure: "0", title: "photos kept or sent", text: "Pictures are checked on the phone and then thrown away." },
      { figure: "4 of 5", title: "looks must agree", text: "The app names a note only when it is sure. Otherwise, it stays silent." },
      { figure: "Free", title: "and open source", text: "Anyone can read the code and check what it does." },
    ],
    sizeTitle: "Small enough for a low-cost phone",
    sizeLead: "The goal is a 34 MB app that runs well on phones costing $100 to $180.",
    parts: {
      app: "The app itself",
      reading: "Khmer and English reading",
      money: "Banknote recognition",
      history: "Your history",
      sounds: "Recorded voices",
    },
    voices: "Natural voices for reading labels will be an extra download: about 28 MB for Khmer and 18 MB for English.",
  },
  progress: {
    title: "Where we are now",
    lead: "The app's foundations are built and tested. What's missing is its eyes and its voice.",
    states: { built: "Built", partly: "Partly built", next: "To do" },
    steps: [
      { state: "built", title: "An app you can use without looking", text: "Gestures, vibrations, and Khmer and English text." },
      { state: "next", title: "Teach it Cambodian money", text: "More than 12,000 photos of real banknotes. The photo guide and training tools are ready." },
      { state: "partly", title: "Live money reading", text: "The camera and safety checks work. They need the trained model." },
      { state: "partly", title: "Medicine reading", text: "It can pick out names, doses, and dates from text. It still needs to read text from a photo." },
      { state: "partly", title: "Voices and history", text: "Saving results on the phone works. The spoken voices are still to come." },
      { state: "next", title: "Testing in Phnom Penh, then release", text: "We plan to test with blind and low-vision people, alongside Krousar Thmey and CDPO." },
    ],
  },
  help: {
    title: "Lend it your eyes",
    lead: "The app learns by looking at real money. You don't need to write code to help.",
    photos: { title: "Photograph banknotes", text: "Follow the guide to take useful photos of riel and dollars.", link: "Read the photo guide" },
    ideas: { title: "Share what you need", text: "If you are blind or have low vision, tell us what would help most.", link: "Write to us on GitHub" },
    code: { title: "Work on the app", text: "Mobile, machine learning, and Khmer speech all need people.", link: "See the code" },
  },
  footer: {
    safetyTitle: "Always check your medicine",
    safety:
      "Chak-Khu helps with reading only. Confirm every medicine, dose, and expiry date with a pharmacist, a doctor, or someone you trust.",
    spec: "Technical specification (PDF)",
    made: "Chak-Khu (ចក្ខុ) means “eye”. Made for Cambodia.",
  },
};

export type Copy = typeof en;
export type NoteId = keyof Copy["hero"]["notes"];
export type PatternId = keyof Copy["touch"]["patterns"];

const km: Copy = {
  skipToContent: "រំលងទៅខ្លឹមសារសំខាន់",
  languageSwitch: "English",
  useLight: "ប្រើពណ៌ភ្លឺ",
  useDark: "ប្រើពណ៌ងងឹត",
  nav: {
    label: "ម៉ឺនុយសំខាន់",
    menu: "ម៉ឺនុយ",
    close: "បិទ",
    links: {
      medicine: "ថ្នាំ",
      touch: "រំញ័រ",
      privacy: "ឯកជនភាព",
      progress: "វឌ្ឍនភាព",
      help: "ចូលរួមជួយ",
    },
  },
  hero: {
    // \u2060 keeps the words for "medicine label" on one line.
    title: "ស្គាល់លុយ អានស្លាក\u2060ថ្នាំ ដោយខ្លួនឯង។",
    lead: "ចក្ខុ (Chak-Khu) ជាកម្មវិធីឥតគិតថ្លៃ សម្រាប់ជនពិការភ្នែក និងអ្នកខ្សោយគំហើញនៅកម្ពុជា។ គ្រាន់តែតម្រង់ទូរស័ព្ទទៅក្រដាសប្រាក់ ឬប្រអប់ថ្នាំ វានឹងអានឱ្យស្តាប់។ មិនត្រូវការអ៊ីនធឺណិតទេ។",
    status: "កំពុងអភិវឌ្ឍនៅឡើយ។ កម្មវិធីមិនទាន់អាចស្គាល់ក្រដាសប្រាក់ ឬអានស្លាកថ្នាំបានទេ។",
    primary: "ចូលរួមជួយ",
    secondary: "មើលកូដ",
    demoTitle: "ជ្រើសរើសក្រដាសប្រាក់ ដើម្បីមើលរបៀបដែលវានឹងដំណើរការ",
    demoNote: "ការបង្ហាញសាកល្បង ដោយប្រើរូបគំនូរក្រដាសប្រាក់។",
    says: "កម្មវិធីនឹងនិយាយថា",
    listen: "ស្តាប់",
    notes: {
      riel1000: { value: "១,០០០", unit: "រៀល" },
      riel20000: { value: "២០,០០០", unit: "រៀល" },
      riel50000: { value: "៥០,០០០", unit: "រៀល" },
      dollar20: { value: "២០", unit: "ដុល្លារ" },
    },
  },
  medicine: {
    title: "ព័ត៌មានសំខាន់បំផុត អានមុនគេ",
    lead: "ប្រអប់ថ្នាំមានអក្សរតូចៗជាច្រើន។ ចក្ខុនឹងអានតាមលំដាប់ដែលជួយឱ្យអ្នកមានសុវត្ថិភាព។",
    boxLabel: "រូបគំនូរប្រអប់ថ្នាំ៖ Paracetamol 500 mg ផុតកំណត់ខែមីនា ឆ្នាំ២០២៨។",
    steps: [
      { title: "ឈ្មោះថ្នាំ", says: "Paracetamol", text: "ដំបូង ប្រាប់ថាអ្នកកំពុងកាន់ថ្នាំអ្វី។" },
      { title: "កម្រិតថ្នាំ", says: "៥០០ មីលីក្រាម", text: "បន្ទាប់មក ប្រាប់កម្រិតថ្នាំក្នុងមួយគ្រាប់។" },
      {
        title: "ថ្ងៃផុតកំណត់",
        says: "ផុតកំណត់ខែមីនា ឆ្នាំ២០២៨",
        text: "អ្នកនឹងទទួលការព្រមាន ប្រសិនបើថ្នាំផុតកំណត់ ឬនឹងផុតកំណត់ក្នុងរយៈពេល ៣០ ថ្ងៃ។",
      },
      {
        title: "ព័ត៌មានផ្សេងទៀត",
        says: "ស្លាកទាំងមូល",
        text: "ចុងក្រោយ អានអក្សរដែលនៅសល់ម្តងមួយប្រយោគ។ អ្នកអាចបញ្ឈប់ពេលណាក៏បាន។",
      },
    ],
    unsure: "ប្រសិនបើរូបព្រាលពេក កម្មវិធីនឹងសុំឱ្យថតម្តងទៀត។ វាមិនទាយកម្រិតថ្នាំឡើយ។",
  },
  touch: {
    title: "រាប់លុយ ដោយមិនបាច់បញ្ចេញសំឡេង",
    lead: "ក្រដាសប្រាក់នីមួយៗមានចង្វាក់រំញ័រខុសគ្នា ដូច្នេះអ្នកអាចពិនិត្យលុយអាប់នៅផ្សារដោយមិនឱ្យអ្នកដទៃដឹង។",
    hint: "ជ្រើសរើសមួយដើម្បីសាកល្បង។ អ្នកនឹងឮសំឡេងទាបៗ ហើយទូរស័ព្ទខ្លះនឹងញ័រផងដែរ។",
    slow: "ខ្សែនេះផ្លាស់ទីយឺតជាងរំញ័រពិត។",
    played: "បានសាកល្បង",
    patterns: {
      small: { name: "ប្រាក់រៀលតម្លៃតូច", range: "៥០ ដល់ ២,០០០ រៀល", feel: "ញ័រខ្លី ១ ដង" },
      medium: { name: "ប្រាក់រៀលតម្លៃមធ្យម", range: "៥,០០០ ដល់ ២០,០០០ រៀល", feel: "ញ័រខ្លី ២ ដង" },
      large: { name: "ប្រាក់រៀលតម្លៃធំ", range: "៣០,០០០ ដល់ ២០០,០០០ រៀល", feel: "ញ័រខ្លី ៣ ដង" },
      dollar: { name: "ប្រាក់ដុល្លារ", range: "១ ដល់ ១០០ ដុល្លារ", feel: "ញ័រវែង ១ ខ្លី ១" },
      warning: { name: "ការព្រមាន", range: "ស្លាកព្រាល ឬថ្នាំផុតកំណត់", feel: "ញ័រញាប់ ៣ ដង" },
      ready: { name: "រួចរាល់", range: "កម្មវិធីរួចរាល់ ឬបានប្តូរមុខងារ", feel: "ញ័រខ្លីបំផុត ១ ដង" },
    },
  },
  gestures: {
    title: "មិនបាច់ស្វែងរកប៊ូតុង",
    lead: "អេក្រង់ទាំងមូលគឺជាប៊ូតុងបញ្ជា។",
    items: {
      swipe: { title: "អូសឆ្វេង ឬស្តាំ", text: "ប្តូររវាងលុយ ថ្នាំ និងប្រវត្តិ" },
      tap: { title: "ប៉ះមួយដង", text: "ស្កេនស្លាកថ្នាំ" },
      double: { title: "ប៉ះពីរដង", text: "ស្តាប់លទ្ធផលចុងក្រោយម្តងទៀត" },
      three: { title: "ប៉ះដោយម្រាមដៃបី", text: "ប្តូរទៅប្រើតែរំញ័រ" },
      volume: { title: "ចុចប៊ូតុងសំឡេង", text: "ថតរូប ឬផ្អាកសំឡេងអាន" },
    },
  },
  privacy: {
    title: "អ្វីៗទាំងអស់នៅក្នុងទូរស័ព្ទ",
    lead: "អ្វីដែលអ្នកទិញ រកបាន ឬថ្នាំដែលអ្នកលេប ជារឿងផ្ទាល់ខ្លួនរបស់អ្នក។",
    facts: [
      { figure: "០", title: "រូបថតដែលរក្សាទុក ឬផ្ញើចេញ", text: "រូបភាពត្រូវបានពិនិត្យក្នុងទូរស័ព្ទ រួចលុបចោល។" },
      { figure: "៤ ក្នុង ៥", title: "ដងត្រូវដូចគ្នា", text: "កម្មវិធីប្រាប់តម្លៃលុយតែពេលវាប្រាកដ។ បើមិនប្រាកដ វានៅស្ងៀម។" },
      { figure: "ឥតគិតថ្លៃ", title: "និងបើកកូដជាសាធារណៈ", text: "អ្នកណាក៏អាចមើលកូដ និងពិនិត្យអ្វីដែលវាធ្វើ។" },
    ],
    sizeTitle: "តូចល្មមសម្រាប់ទូរស័ព្ទតម្លៃសមរម្យ",
    sizeLead: "គោលដៅគឺកម្មវិធីទំហំ 34 MB ដែលដំណើរការល្អលើទូរស័ព្ទតម្លៃ $100 ដល់ $180។",
    parts: {
      app: "កម្មវិធីគោល",
      reading: "ការអានអក្សរខ្មែរ និងអង់គ្លេស",
      money: "ការស្គាល់ក្រដាសប្រាក់",
      history: "ប្រវត្តិរបស់អ្នក",
      sounds: "សំឡេងថតទុក",
    },
    voices: "សំឡេងធម្មជាតិសម្រាប់អានស្លាក នឹងជាការទាញយកបន្ថែម៖ ប្រហែល 28 MB សម្រាប់ភាសាខ្មែរ និង 18 MB សម្រាប់ភាសាអង់គ្លេស។",
  },
  progress: {
    title: "យើងធ្វើបានដល់ណាហើយ",
    lead: "មូលដ្ឋានគ្រឹះរបស់កម្មវិធីត្រូវបានបង្កើត និងសាកល្បងរួចហើយ។ អ្វីដែលនៅខ្វះគឺភ្នែក និងសំឡេងរបស់វា។",
    states: { built: "រួចរាល់", partly: "រួចមួយផ្នែក", next: "មិនទាន់ធ្វើ" },
    steps: [
      { state: "built", title: "កម្មវិធីដែលប្រើបានដោយមិនបាច់មើល", text: "កាយវិការ រំញ័រ និងអក្សរខ្មែរ និងអង់គ្លេស។" },
      { state: "next", title: "បង្រៀនវាឱ្យស្គាល់លុយកម្ពុជា", text: "ត្រូវការរូបថតក្រដាសប្រាក់ពិតជាង ១២,០០០ សន្លឹក។ មគ្គុទ្ទេសក៍ថតរូប និងឧបករណ៍បង្វឹករួចរាល់ហើយ។" },
      { state: "partly", title: "ការអានលុយផ្ទាល់", text: "កាមេរ៉ា និងការត្រួតពិនិត្យសុវត្ថិភាពដំណើរការហើយ។ នៅខ្វះម៉ូដែលដែលបានបង្វឹក។" },
      { state: "partly", title: "ការអានស្លាកថ្នាំ", text: "វាអាចរកឈ្មោះ កម្រិតថ្នាំ និងថ្ងៃផុតកំណត់ពីអក្សរ។ វាមិនទាន់អាចអានអក្សរពីរូបថតបានទេ។" },
      { state: "partly", title: "សំឡេង និងប្រវត្តិ", text: "ការរក្សាទុកលទ្ធផលក្នុងទូរស័ព្ទដំណើរការហើយ។ សំឡេងអាននឹងមកតាមក្រោយ។" },
      { state: "next", title: "សាកល្បងនៅភ្នំពេញ រួចចេញផ្សាយ", text: "យើងគ្រោងសាកល្បងជាមួយជនពិការភ្នែក និងអ្នកខ្សោយគំហើញ រួមជាមួយអង្គការគ្រួសារថ្មី និង CDPO។" },
    ],
  },
  help: {
    title: "ជួយធ្វើជាភ្នែករបស់វា",
    lead: "កម្មវិធីរៀនដោយមើលលុយពិត។ អ្នកអាចជួយបាន ទោះមិនចេះសរសេរកូដក៏ដោយ។",
    photos: { title: "ថតរូបក្រដាសប្រាក់", text: "ធ្វើតាមមគ្គុទ្ទេសក៍ ដើម្បីថតរូបប្រាក់រៀល និងដុល្លារឱ្យបានល្អ។", link: "អានមគ្គុទ្ទេសក៍ថតរូប" },
    ideas: { title: "ប្រាប់ពីតម្រូវការរបស់អ្នក", text: "ប្រសិនបើអ្នកពិការភ្នែក ឬខ្សោយគំហើញ សូមប្រាប់យើងថាអ្វីជួយអ្នកបានច្រើនបំផុត។", link: "សរសេរមកយើងនៅលើ GitHub" },
    code: { title: "ជួយបង្កើតកម្មវិធី", text: "យើងត្រូវការអ្នកជួយផ្នែកកម្មវិធីទូរស័ព្ទ AI និងសំឡេងខ្មែរ។", link: "មើលកូដ" },
  },
  footer: {
    safetyTitle: "សូមពិនិត្យថ្នាំរបស់អ្នកជានិច្ច",
    safety:
      "ចក្ខុជួយតែក្នុងការអានប៉ុណ្ណោះ។ សូមផ្ទៀងផ្ទាត់ថ្នាំ កម្រិតប្រើ និងថ្ងៃផុតកំណត់ ជាមួយឱសថការី គ្រូពេទ្យ ឬអ្នកដែលអ្នកទុកចិត្ត។",
    spec: "ឯកសារបច្ចេកទេស (PDF)",
    made: "ចក្ខុ (Chak-Khu) មានន័យថា «ភ្នែក»។ បង្កើតឡើងសម្រាប់កម្ពុជា។",
  },
};

export const CONTENT: Record<Locale, Copy> = { en, km };

/** Vibration timings from the mobile app: wait, buzz, wait, buzz, in milliseconds. */
export const PATTERNS: Record<PatternId, number[]> = {
  small: [0, 80],
  medium: [0, 80, 60, 80],
  large: [0, 80, 60, 80, 60, 80],
  dollar: [0, 200, 80, 60],
  warning: [0, 50, 40, 50, 40, 50],
  ready: [0, 40],
};

export const NOTES: Record<
  NoteId,
  { numeral: string; sign: string; from: string; to: string; ink: string; pattern: PatternId }
> = {
  riel50000: { numeral: "50000", sign: "៛", from: "#f3c9a0", to: "#c9683f", ink: "#4a1c0c", pattern: "large" },
  riel20000: { numeral: "20000", sign: "៛", from: "#f6c3cf", to: "#b84a70", ink: "#4b0f28", pattern: "medium" },
  riel1000: { numeral: "1000", sign: "៛", from: "#c9dcf6", to: "#5f8fd0", ink: "#102f5c", pattern: "small" },
  dollar20: { numeral: "20", sign: "$", from: "#dfe6cf", to: "#8fa77c", ink: "#1f3320", pattern: "dollar" },
};

/** Size targets in megabytes, from the technical specification. */
export const SIZE_PARTS: { id: keyof Copy["privacy"]["parts"]; size: number }[] = [
  { id: "app", size: 18 },
  { id: "reading", size: 9.2 },
  { id: "money", size: 4.5 },
  { id: "history", size: 1.5 },
  { id: "sounds", size: 0.8 },
];
