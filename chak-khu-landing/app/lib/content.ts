export type Locale = "en" | "km";

export interface HapticPatternItem {
  id: string;
  event: string;
  timingsMs: number[];
  tactile: string;
  meaning: string;
  accent: "focus" | "khr" | "usd" | "alert";
}

export interface RoadmapPhase {
  phase: string;
  title: string;
  status: "foundation" | "planned";
  statusLabel: string;
  summary: string;
}

export interface LandingCopy {
  skipToContent: string;
  brandSubtitle: string;
  navLabel: string;
  nav: {
    features: string;
    accessibility: string;
    architecture: string;
    roadmap: string;
    github: string;
  };
  langSwitchLabel: string;
  hero: {
    eyebrow: string;
    title: string;
    lead: string;
    primaryCta: string;
    secondaryCta: string;
    statusBannerTitle: string;
    statusBannerBody: string;
  };
  principles: {
    heading: string;
    items: Array<{ metric: string; title: string; detail: string }>;
  };
  features: {
    heading: string;
    intro: string;
    currency: {
      tag: string;
      title: string;
      summary: string;
      bullets: string[];
    };
    medicine: {
      tag: string;
      title: string;
      summary: string;
      bullets: string[];
    };
  };
  accessibility: {
    heading: string;
    intro: string;
    gesturesTitle: string;
    gestures: Array<{ gesture: string; action: string }>;
    hapticsTitle: string;
    hapticsHint: string;
    hapticsTestLabel: string;
    hapticsSimulatedPrefix: string;
    hapticsVibratedPrefix: string;
    patterns: HapticPatternItem[];
  };
  architecture: {
    heading: string;
    intro: string;
    tableCaption: string;
    columns: [string, string, string];
    rows: Array<[string, string, string]>;
  };
  roadmap: {
    heading: string;
    intro: string;
    phases: RoadmapPhase[];
  };
  footer: {
    disclaimerTitle: string;
    disclaimerBody: string;
    openSourceNote: string;
    repoLink: string;
    specLink: string;
  };
}

export const CONTENT: Record<Locale, LandingCopy> = {
  en: {
    skipToContent: "Skip to main content",
    brandSubtitle: "Offline Accessibility Reader",
    navLabel: "Primary",
    nav: {
      features: "Features",
      accessibility: "Blind-First UX",
      architecture: "Architecture",
      roadmap: "Roadmap",
      github: "GitHub",
    },
    langSwitchLabel: "ភាសាខ្មែរ",
    hero: {
      eyebrow: "OPEN-SOURCE · 100% ON-DEVICE · CAMBODIA",
      title: "Independent cash and medicine reading, completely offline.",
      lead: "Chak-Khu (ចក្ខុ) is a free, zero-cloud mobile accessibility reader engineered for blind and low-vision people in Cambodia—built Khmer-first and English-ready for entry-level Android and iOS phones.",
      primaryCta: "View Repository on GitHub",
      secondaryCta: "Explore Blind-First UX",
      statusBannerTitle: "Active Early-Stage Development",
      statusBannerBody:
        "The Flutter Clean Architecture app shell, blind-first gesture & haptic layer, Khmer/English medical label parser, Drift SQLite history, and Mutual RAM Eviction runtime are built and tested. Trained banknote ONNX weights and native OCR/TTS packs are upcoming milestones.",
    },
    principles: {
      heading: "Core Design Guarantees",
      items: [
        {
          metric: "$0 / mo",
          title: "Zero Cloud & Zero Telemetry",
          detail:
            "Every vision model, OCR pass, and speech synthesizer runs locally—even in Airplane Mode. No INTERNET permission required for core scanning.",
        },
        {
          metric: "< 200 MB",
          title: "Built for $100–$180 Phones",
          detail:
            "Mutual RAM Eviction guarantees currency ONNX weights and medicine OCR/TTS buffers never sit in memory at the same time on 3 GB RAM devices.",
        },
        {
          metric: "21 : 1",
          title: "WCAG AAA True Black OLED",
          detail:
            "Glare-free #000000 canvas with #FFD60A focus cues, minimum 64 dp touch targets, TalkBack/VoiceOver semantics, and bundled Ubuntu + Kantumruy Pro fonts.",
        },
      ],
    },
    features: {
      heading: "Two Daily Independence Barriers, One Lean App",
      intro:
        "Designed around Cambodia's dual-currency cash economy and bilingual Khmer/English pharmaceutical packaging. Both readers are still being built: the app cannot recognise banknotes or read medicine labels yet.",
      currency: {
        tag: "CURRENCY · លុយ",
        title: "Dual-Currency Cash Reader (KHR & USD)",
        summary:
          "Will recognise 14 Cambodian Riel denominations (50 ៛ to 200,000 ៛, including 2013, 2014, 2024, and 2026 series) plus $1 to $100 US dollar bills.",
        bullets: [
          "5-frame temporal consensus (≥ 4/5 frames at ≥ 85% confidence) with 2000 ms repeat cooldown.",
          "Dedicated background_negative class planned for market stalls, palms, and woven mats.",
          "Planned pre-recorded Khmer & English .wav soundboard, plus discreet haptic-only counting.",
          "6–8 FPS adaptive throttling and 45-second idle auto-suspend to protect battery and thermals.",
        ],
      },
      medicine: {
        tag: "MEDICINE · ថ្នាំ",
        title: "Safety-First Medicine & Label Reader",
        summary:
          "Will read printed Khmer and English prescription boxes and bottles with deterministic safety prioritization and strict blur rejection.",
        bullets: [
          "Strict readout order: Drug Name → Dosage / Strength → Expiration Date → Full Label Text.",
          "High-visibility red expiry alert + warning haptic when expired or expiring within 30 days.",
          "Safety guardrail rejects blurry OCR below 70% confidence instead of guessing dosages.",
          "Planned clause-by-clause offline neural TTS (Khmer ។ and English .?!) targeting < 300 ms first audio.",
        ],
      },
    },
    accessibility: {
      heading: "Blind-First Ergonomics",
      intro:
        "Operate the entire app without looking at menus. Every visual indicator is paired with spoken announcements and distinct tactile pulses.",
      gesturesTitle: "Full-Screen Non-Visual Gestures",
      gestures: [
        {
          gesture: "Swipe Left / Right",
          action: "Cycle modes: Currency ↔ Medicine ↔ History & Packs",
        },
        {
          gesture: "Single Tap (Medicine)",
          action: "Lock autofocus, trigger auto-torch if dark, and scan label",
        },
        {
          gesture: "Double Tap Anywhere",
          action: "Repeat the last spoken denomination or label announcement",
        },
        {
          gesture: "3-Finger Tap",
          action: "Toggle Discreet Haptic-Only Mode for quiet market/ATM use",
        },
        {
          gesture: "Volume Up / Down",
          action: "Tactile hardware shutter or pause/resume speech playback",
        },
      ],
      hapticsTitle: "Interactive Haptic Pulse Dictionary",
      hapticsHint:
        "Select any event to inspect its exact millisecond timing pattern (and feel it on devices that support web vibration).",
      hapticsTestLabel: "Preview pulse",
      hapticsSimulatedPrefix: "Pattern selected:",
      hapticsVibratedPrefix: "Played vibration pattern:",
      patterns: [
        {
          id: "ready",
          event: "System Ready / Mode Switch",
          timingsMs: [0, 40],
          tactile: "1 ultra-short tick",
          meaning: "Mode initialized or autofocus locked",
          accent: "focus",
        },
        {
          id: "small-khr",
          event: "Small KHR Tier",
          timingsMs: [0, 80],
          tactile: "1 short pulse",
          meaning: "50 ៛ to 2,000 ៛",
          accent: "khr",
        },
        {
          id: "med-khr",
          event: "Medium KHR Tier",
          timingsMs: [0, 80, 60, 80],
          tactile: "2 short pulses",
          meaning: "5,000 ៛ to 20,000 ៛",
          accent: "khr",
        },
        {
          id: "large-khr",
          event: "Large KHR Tier",
          timingsMs: [0, 80, 60, 80, 60, 80],
          tactile: "3 short pulses",
          meaning: "30,000 ៛ to 200,000 ៛",
          accent: "khr",
        },
        {
          id: "usd",
          event: "US Dollar Bill",
          timingsMs: [0, 200, 80, 60],
          tactile: "1 long buzz + 1 tick",
          meaning: "$1 to $100 USD",
          accent: "usd",
        },
        {
          id: "warn",
          event: "Framing / Expiry Warning",
          timingsMs: [0, 50, 40, 50, 40, 50],
          tactile: "Rapid triple buzz",
          meaning: "Blurry text, glare, or expired medicine",
          accent: "alert",
        },
      ],
    },
    architecture: {
      heading: "Target Footprint & On-Device Budget",
      intro:
        "Lean base install (~34 MB) with optional SHA-256 verified downloadable voice and regional currency packs.",
      tableCaption: "Chak-Khu target component size and runtime budget",
      columns: ["Component", "Technology", "Target Budget"],
      rows: [
        [
          "Mobile Core & UI",
          "Flutter + Riverpod + Bundled Ubuntu & Kantumruy Pro",
          "~18.0 MB base",
        ],
        [
          "Banknote Vision Model",
          "INT8 MobileNetV3-Small / YOLO11n (ONNX Runtime)",
          "~4.5 MB · 15–40 ms",
        ],
        [
          "Currency Soundboard",
          "25 pre-recorded Khmer & English 16-bit .wav clips",
          "~0.8 MB · 0 ms synth",
        ],
        [
          "Base Bilingual OCR",
          "Tesseract 5.5 tessdata_fast (khm + eng) + OpenCV",
          "~9.2 MB · 0.8–1.5 s",
        ],
        [
          "Local Persistence",
          "Drift / SQLite (scan_history, saved_medicines, offline_packs)",
          "~1.5 MB · 100% local",
        ],
        [
          "Optional Neural Voices",
          "Sherpa-ONNX mms-tts-khm (~28 MB) & Piper EN (~18 MB)",
          "On-demand · SHA-256",
        ],
      ],
    },
    roadmap: {
      heading: "Build Roadmap & Community Co-Design",
      intro:
        "Developed transparently with planned Phnom Penh field audits alongside Krousar Thmey and the Cambodian Disabled People's Organization (CDPO).",
      phases: [
        {
          phase: "Phase 0",
          title: "Blind-First Shell & Gestures",
          status: "foundation",
          statusLabel: "Implemented",
          summary:
            "Clean Architecture shell, WCAG AAA OLED theme, bundled Ubuntu + Kantumruy Pro fonts, full-screen gestures, and 7-event haptic dictionary.",
        },
        {
          phase: "Phase 1",
          title: "KHR + USD Dataset & INT8 PTQ",
          status: "planned",
          statusLabel: "Upcoming",
          summary:
            "12,000+ real Cambodian banknote photographs, PyTorch transfer learning, and calibrated ONNX Opset 18 INT8 quantization.",
        },
        {
          phase: "Phase 2",
          title: "Live Currency Reader MVP",
          status: "foundation",
          statusLabel: "Core Pipeline Built",
          summary:
            "5-frame temporal consensus filter, 6–8 FPS throttled live scanner, 45s idle auto-suspend, torch control, and soundboard boundary ready for ONNX weights.",
        },
        {
          phase: "Phase 3",
          title: "Medicine & Label OCR Pipeline",
          status: "foundation",
          statusLabel: "Parser & UI Built",
          summary:
            "Deterministic Khmer/English dosage & expiry parser, <70% blur guardrail, and safety-prioritized result sheet ready for native Tesseract bindings.",
        },
        {
          phase: "Phase 4",
          title: "SQLite, RAM Eviction & Streaming TTS",
          status: "foundation",
          statusLabel: "Core Runtime Built",
          summary:
            "Drift SQLite schema, reactive History & Packs UI, Mutual RAM Eviction coordinator, streaming SHA-256 verifier, and Khmer/English clause splitter.",
        },
        {
          phase: "Phase 5",
          title: "Field Audits & Public Launch",
          status: "planned",
          statusLabel: "Upcoming",
          summary:
            "Profiling on $100–$180 Android phones, compensated co-design trials in Phnom Penh, and reproducible releases on GitHub, F-Droid, and Google Play.",
        },
      ],
    },
    footer: {
      disclaimerTitle: "Medical Safety Notice",
      disclaimerBody:
        "Chak-Khu is an assistive reading tool only. Always verify critical prescriptions, dosages, and expiration dates with a licensed pharmacist, doctor, or trusted person.",
      openSourceNote: "Chak-Khu (ចក្ខុ) · Built for accessible independence in Cambodia.",
      repoLink: "GitHub Repository",
      specLink: "Technical Specification (PDF)",
    },
  },
  km: {
    skipToContent: "រំលងទៅខ្លឹមសារសំខាន់",
    brandSubtitle: "កម្មវិធីអានក្រៅបណ្តាញសម្រាប់ជនពិការភ្នែក",
    navLabel: "ម៉ឺនុយសំខាន់",
    nav: {
      features: "មុខងារ",
      accessibility: "ការប្រើប្រាស់ងាយស្រួល",
      architecture: "ស្ថាបត្យកម្ម",
      roadmap: "ផែនទីបង្ហាញផ្លូវ",
      github: "GitHub",
    },
    langSwitchLabel: "English",
    hero: {
      eyebrow: "ប្រភពបើកចំហ · ដំណើរការក្រៅបណ្តាញ ១០០% · កម្ពុជា",
      title: "អានក្រដាសប្រាក់ និងស្លាកថ្នាំដោយឯករាជ្យ មិនបាច់មានអ៊ីនធឺណិត។",
      lead: "ចក្ខុ (Chak-Khu) គឺជាកម្មវិធីជំនួយទូរស័ព្ទឥតគិតថ្លៃ និងគ្មានពពក (Zero-Cloud) សម្រាប់ជនពិការភ្នែក និងអ្នកខ្សោយគំហើញនៅកម្ពុជា — បង្កើតឡើងដោយផ្តល់អាទិភាពភាសាខ្មែរ និងអង់គ្លេស សម្រាប់ទូរស័ព្ទ Android និង iOS តម្លៃសមរម្យ។",
      primaryCta: "មើលកូដនៅលើ GitHub",
      secondaryCta: "ស្វែងយល់ពីការប្រើប្រាស់ដោយមិនបាច់មើល",
      statusBannerTitle: "កំពុងអភិវឌ្ឍដំណាក់កាលដំបូង",
      statusBannerBody:
        "រចនាសម្ព័ន្ធកម្មវិធី Flutter ប្រព័ន្ធកាយវិការ និងរំញ័រ កម្មវិធីវិភាគស្លាកថ្នាំខ្មែរ/អង់គ្លេស ឃ្លាំងទិន្នន័យ SQLite និងប្រព័ន្ធគ្រប់គ្រង RAM ត្រូវបានបង្កើត និងសាកល្បងរួចហើយ។ ម៉ូដែល ONNX ក្រដាសប្រាក់ និងម៉ាស៊ីន OCR/TTS នឹងបញ្ចូលក្នុងដំណាក់កាលបន្ទាប់។",
    },
    principles: {
      heading: "គោលការណ៍ស្នូលនៃការរចនា",
      items: [
        {
          metric: "$0 / ខែ",
          title: "គ្មានពពក និងគ្មានការតាមដាន",
          detail:
            "ម៉ូដែល AI ការអានអក្សរ OCR និងសំឡេងនិយាយទាំងអស់ដំណើរការលើទូរស័ព្ទផ្ទាល់ — ទោះបីបើក Airplane Mode ក៏ដោយ។ មិនទាមទារសិទ្ធិ INTERNET ឡើយ។",
        },
        {
          metric: "< 200 MB",
          title: "សម្រាប់ទូរស័ព្ទតម្លៃ $100–$180",
          detail:
            "ប្រព័ន្ធ Mutual RAM Eviction ធានាថាម៉ូដែលស្កេនលុយ និងម៉ូដែលអានថ្នាំមិនត្រូវបានផ្ទុកក្នុង RAM ព្រមគ្នាឡើយ ដើម្បីឱ្យដើរស្រួលលើទូរស័ព្ទ RAM 3 GB។",
        },
        {
          metric: "21 : 1",
          title: "ពណ៌ខ្មៅសុទ្ធ WCAG AAA",
          detail:
            "ផ្ទៃពណ៌ខ្មៅសុទ្ធ #000000 កាត់បន្ថយពន្លឺចាំង ជាមួយពណ៌លឿង #FFD60A ប៊ូតុងធំ ≥ 64 dp គាំទ្រ TalkBack/VoiceOver និងពុម្ពអក្សរ Ubuntu + Kantumruy Pro។",
        },
      ],
    },
    features: {
      heading: "ដោះស្រាយបញ្ហាប្រចាំថ្ងៃពីរយ៉ាង ក្នុងកម្មវិធីតូចមួយ",
      intro:
        "រចនាឡើងសម្រាប់ការចាយវាយរូបិយប័ណ្ណពីរនៅកម្ពុជា និងស្លាកថ្នាំដែលមានភាសាខ្មែរ និងអង់គ្លេស។ មុខងារទាំងពីរកំពុងអភិវឌ្ឍនៅឡើយ៖ កម្មវិធីមិនទាន់អាចស្គាល់ក្រដាសប្រាក់ ឬអានស្លាកថ្នាំបានទេ។",
      currency: {
        tag: "លុយ · CURRENCY",
        title: "ម៉ាស៊ីនស្កេនប្រាក់រៀល និងដុល្លារ (KHR & USD)",
        summary:
          "នឹងស្គាល់ក្រដាសប្រាក់រៀលទាំង ១៤ ប្រភេទ (៥០ ៛ ដល់ ២០០,០០០ ៛ រួមទាំងស៊េរី ២០១៣, ២០១៤, ២០២៤ និង ២០២៦) និងក្រដាសប្រាក់ដុល្លារ $1 ដល់ $100។",
        bullets: [
          "តម្រងផ្ទៀងផ្ទាត់ ៥ ហ្វ្រេម (≥ 4/5 ហ្វ្រេម នៅភាពជាក់លាក់ ≥ 85%) ជាមួយរយៈពេលសម្រាក ២ វិនាទី។",
          "គ្រោងបន្ថែមថ្នាក់ background_negative ដើម្បីការពារការច្រឡំជាមួយតុ កន្ទេល ឬបាតដៃ។",
          "គ្រោងបន្ថែមសំឡេង .wav ថតទុកជាមុនជាភាសាខ្មែរ និងអង់គ្លេស រួមជាមួយមុខងាររំញ័រស្ងាត់។",
          "កាត់បន្ថយល្បឿនកាមេរ៉ាមក 6–8 FPS និងផ្អាកស្វ័យប្រវត្តិក្រោយ ៤៥ វិនាទី ដើម្បីសន្សំថ្ម។",
        ],
      },
      medicine: {
        tag: "ថ្នាំ · MEDICINE",
        title: "ម៉ាស៊ីនអានស្លាកថ្នាំផ្តល់អាទិភាពសុវត្ថិភាព",
        summary:
          "នឹងអានអក្សរខ្មែរ និងអង់គ្លេសលើដបថ្នាំ ឬប្រអប់ថ្នាំ ដោយរៀបលំដាប់ព័ត៌មានសំខាន់បំផុតមុនគេ និងបដិសេធរូបភាពព្រាល។",
        bullets: [
          "លំដាប់អានសុវត្ថិភាព៖ ឈ្មោះថ្នាំ → កម្រិតប្រើ → ថ្ងៃផុតកំណត់ → អត្ថបទណែនាំពេញ។",
          "សញ្ញាព្រមានពណ៌ក្រហម និងរំញ័រខ្លាំង ប្រសិនបើថ្នាំផុតកំណត់ ឬនៅសល់ ≤ ៣០ ថ្ងៃ។",
          "មិនទស្សន៍ទាយឡើយ៖ បដិសេធអត្ថបទព្រាលដែលមានភាពជាក់លាក់ក្រោម 70%។",
          "គ្រោងអានសំឡេងក្រៅបណ្តាញតាមប្រយោគ (។ និង .?!) ដើម្បីចេញសំឡេងដំបូងក្រោម 300 ms។",
        ],
      },
    },
    accessibility: {
      heading: "ការរចនាសម្រាប់ការប្រើប្រាស់ដោយមិនបាច់មើល",
      intro:
        "អាចបញ្ជាកម្មវិធីទាំងមូលដោយមិនបាច់រកម៉ឺនុយ។ រាល់សញ្ញាទាំងអស់មានទាំងសំឡេង និងចង្វាក់រំញ័រខុសគ្នាច្បាស់លាស់។",
      gesturesTitle: "កាយវិការពេញអេក្រង់",
      gestures: [
        {
          gesture: "អូសឆ្វេង / ស្តាំ",
          action: "ប្តូរមុខងារ៖ លុយ ↔ ថ្នាំ ↔ ប្រវត្តិ និងកញ្ចប់ទិន្នន័យ",
        },
        {
          gesture: "ប៉ះមួយដង (មុខងារថ្នាំ)",
          action: "ចាប់ហ្វូកឹស បើកពិលស្វ័យប្រវត្តិបើងងឹត និងស្កេនស្លាកថ្នាំ",
        },
        {
          gesture: "ប៉ះពីរដងកន្លែងណាក៏បាន",
          action: "ស្តាប់ឡើងវិញនូវតម្លៃប្រាក់ ឬអត្ថបទដែលទើបអានចុងក្រោយ",
        },
        {
          gesture: "ប៉ះម្រាមដៃ ៣ ព្រមគ្នា",
          action: "បើក/បិទ មុខងាររំញ័រស្ងាត់សម្រាប់រាប់លុយនៅផ្សារ ឬម៉ាស៊ីន ATM",
        },
        {
          gesture: "ប៊ូតុងសំឡេង ឡើង / ចុះ",
          action: "ប្រើជាប៊ូតុងថតរូប ឬផ្អាក/បន្តការអានសំឡេង",
        },
      ],
      hapticsTitle: "វចនានុក្រមចង្វាក់រំញ័រអន្តរកម្ម",
      hapticsHint:
        "ចុចលើព្រឹត្តិការណ៍ណាមួយ ដើម្បីមើលចង្វាក់មិល្លីវិនាទីពិតប្រាកដ (និងសាកល្បងរំញ័រលើទូរស័ព្ទដែលគាំទ្រ)។",
      hapticsTestLabel: "សាកល្បងរំញ័រ",
      hapticsSimulatedPrefix: "បានជ្រើសរើសចង្វាក់៖",
      hapticsVibratedPrefix: "បានបញ្ចេញចង្វាក់រំញ័រ៖",
      patterns: [
        {
          id: "ready",
          event: "ប្រព័ន្ធរួចរាល់ / ប្តូរមុខងារ",
          timingsMs: [0, 40],
          tactile: "ញ័រខ្លីបំផុត ១ ដង",
          meaning: "មុខងារចាប់ផ្តើម ឬហ្វូកឹសច្បាស់",
          accent: "focus",
        },
        {
          id: "small-khr",
          event: "ប្រាក់រៀលតូច",
          timingsMs: [0, 80],
          tactile: "ញ័រខ្លី ១ ដង",
          meaning: "៥០ ៛ ដល់ ២,០០០ ៛",
          accent: "khr",
        },
        {
          id: "med-khr",
          event: "ប្រាក់រៀលមធ្យម",
          timingsMs: [0, 80, 60, 80],
          tactile: "ញ័រខ្លី ២ ដង",
          meaning: "៥,០០០ ៛ ដល់ ២០,០០០ ៛",
          accent: "khr",
        },
        {
          id: "large-khr",
          event: "ប្រាក់រៀលធំ",
          timingsMs: [0, 80, 60, 80, 60, 80],
          tactile: "ញ័រខ្លី ៣ ដង",
          meaning: "៣០,០០០ ៛ ដល់ ២០០,០០០ ៛",
          accent: "khr",
        },
        {
          id: "usd",
          event: "ក្រដាសប្រាក់ដុល្លារ",
          timingsMs: [0, 200, 80, 60],
          tactile: "ញ័រវែង ១ + ញ័រខ្លី ១",
          meaning: "$1 ដល់ $100 USD",
          accent: "usd",
        },
        {
          id: "warn",
          event: "ព្រមានរូបព្រាល / ផុតកំណត់",
          timingsMs: [0, 50, 40, 50, 40, 50],
          tactile: "ញ័រញាប់ ៣ ដង",
          meaning: "អក្សរព្រាល ចាំងពន្លឺ ឬថ្នាំផុតកំណត់",
          accent: "alert",
        },
      ],
    },
    architecture: {
      heading: "ទំហំកម្មវិធី និងគោលដៅដំណើរការក្រៅបណ្តាញ",
      intro:
        "ទំហំដំឡើងដំបូងតូច (~34 MB) ជាមួយកញ្ចប់សំឡេង និងរូបិយប័ណ្ណបន្ថែមដែលផ្ទៀងផ្ទាត់ដោយ SHA-256។",
      tableCaption: "តារាងទំហំ និងបច្ចេកវិទ្យារបស់ ចក្ខុ",
      columns: ["ផ្នែក", "បច្ចេកវិទ្យា", "គោលដៅទំហំ / ល្បឿន"],
      rows: [
        [
          "កម្មវិធីគោល និង UI",
          "Flutter + Riverpod + ពុម្ពអក្សរ Ubuntu & Kantumruy Pro",
          "~18.0 MB មូលដ្ឋាន",
        ],
        [
          "ម៉ូដែលស្កេនលុយ",
          "INT8 MobileNetV3-Small / YOLO11n (ONNX Runtime)",
          "~4.5 MB · 15–40 ms",
        ],
        [
          "សំឡេងប្រាក់ .wav",
          "ឯកសារសំឡេង .wav ២៥ ឃ្លីប (ខ្មែរ និងអង់គ្លេស)",
          "~0.8 MB · 0 ms",
        ],
        [
          "អានអក្សរ OCR មូលដ្ឋាន",
          "Tesseract 5.5 tessdata_fast (khm + eng) + OpenCV",
          "~9.2 MB · 0.8–1.5 វិនាទី",
        ],
        [
          "ឃ្លាំងទិន្នន័យលើទូរស័ព្ទ",
          "Drift / SQLite (scan_history, saved_medicines, offline_packs)",
          "~1.5 MB · ក្រៅបណ្តាញ ១០០%",
        ],
        [
          "កញ្ចប់សំឡេង Neural បន្ថែម",
          "Sherpa-ONNX mms-tts-khm (~28 MB) & Piper EN (~18 MB)",
          "ទាញយកតាមតម្រូវការ · SHA-256",
        ],
      ],
    },
    roadmap: {
      heading: "ផែនទីបង្ហាញផ្លូវ និងការសហការជាមួយសហគមន៍",
      intro:
        "អភិវឌ្ឍដោយតម្លាភាព ជាមួយគម្រោងសាកល្បងផ្ទាល់នៅភ្នំពេញរួមជាមួយអង្គការ គ្រួសារថ្មី (Krousar Thmey) និង CDPO។",
      phases: [
        {
          phase: "ដំណាក់កាល ០",
          title: "រចនាសម្ព័ន្ធកម្មវិធី និងកាយវិការ",
          status: "foundation",
          statusLabel: "បានបង្កើត",
          summary:
            "ស្ថាបត្យកម្ម Clean Architecture ផ្ទៃ OLED ពណ៌ច្បាស់ ពុម្ពអក្សរ Ubuntu + Kantumruy Pro កាយវិការពេញអេក្រង់ និងវចនានុក្រមរំញ័រ។",
        },
        {
          phase: "ដំណាក់កាល ១",
          title: "សំណុំទិន្នន័យ KHR + USD និង INT8",
          status: "planned",
          statusLabel: "បន្ទាប់",
          summary:
            "ថតរូបក្រដាសប្រាក់ជាង ១២,០០០ សន្លឹក បង្វឹកម៉ូដែល PyTorch និងបម្លែងជា ONNX INT8។",
        },
        {
          phase: "ដំណាក់កាល ២",
          title: "ម៉ាស៊ីនស្កេនលុយផ្ទាល់ MVP",
          status: "foundation",
          statusLabel: "បំពង់ស្នូលរួចរាល់",
          summary:
            "តម្រង ៥ ហ្វ្រេម ល្បឿន 6–8 FPS ផ្អាកស្វ័យប្រវត្តិ ៤៥ វិនាទី ប៊ូតុងពិល និងចំណុចភ្ជាប់សំឡេង .wav។",
        },
        {
          phase: "ដំណាក់កាល ៣",
          title: "ម៉ាស៊ីនអានស្លាកថ្នាំ OCR",
          status: "foundation",
          statusLabel: "កម្មវិធីវិភាគ និង UI រួចរាល់",
          summary:
            "កម្មវិធីវិភាគកម្រិតប្រើ និងថ្ងៃផុតកំណត់ខ្មែរ/អង់គ្លេស ការពារអក្សរព្រាល <70% និងផ្ទាំងលទ្ធផលសុវត្ថិភាព។",
        },
        {
          phase: "ដំណាក់កាល ៤",
          title: "SQLite ការគ្រប់គ្រង RAM និង TTS",
          status: "foundation",
          statusLabel: "ប្រព័ន្ធស្នូលរួចរាល់",
          summary:
            "តារាង Drift SQLite ផ្ទាំងប្រវត្តិ និងកញ្ចប់ ប្រព័ន្ធ Mutual RAM Eviction ការផ្ទៀងផ្ទាត់ SHA-256 និងការបំបែកប្រយោគ TTS។",
        },
        {
          phase: "ដំណាក់កាល ៥",
          title: "សាកល្បងជាក់ស្តែង និងចេញផ្សាយ",
          status: "planned",
          statusLabel: "បន្ទាប់",
          summary:
            "វាស់ល្បឿនលើទូរស័ព្ទ $100–$180 សាកល្បងជាមួយសហគមន៍នៅភ្នំពេញ និងចេញផ្សាយលើ GitHub, F-Droid និង Google Play។",
        },
      ],
    },
    footer: {
      disclaimerTitle: "សេចក្តីជូនដំណឹងសុវត្ថិភាពវេជ្ជសាស្ត្រ",
      disclaimerBody:
        "ចក្ខុ គឺជាឧបករណ៍ជំនួយក្នុងការអានប៉ុណ្ណោះ។ សូមផ្ទៀងផ្ទាត់វេជ្ជបញ្ជា កម្រិតប្រើប្រាស់ និងថ្ងៃផុតកំណត់ជានិច្ចជាមួយឱសថការី គ្រូពេទ្យ ឬអ្នកដែលទុកចិត្ត។",
      openSourceNote: "ចក្ខុ (Chak-Khu) · បង្កើតឡើងដើម្បីភាពឯករាជ្យ និងសមភាពនៅកម្ពុជា។",
      repoLink: "ឃ្លាំងកូដ GitHub",
      specLink: "ឯកសារបច្ចេកទេស (PDF)",
    },
  },
};
