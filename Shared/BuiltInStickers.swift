import Foundation

enum BuiltInStickers {
    static let all: [StickerItem] = [
        // MARK: - Reactions
        make(
            id: "builtin-dead-lol",
            title: "I'm Dead",
            pack: "Reactions",
            keywords: ["lol", "lmao", "lmfao", "dead", "dying", "funny", "haha", "hahaha", "hilarious", "skull"],
            symbol: "💀",
            caption: "I'M DEAD",
            top: "#1E1B4B",
            bottom: "#4C1D95",
            accent: "#F472B6",
            rotation: -4
        ),
        make(
            id: "builtin-crying-laugh",
            title: "Crying Laughing",
            pack: "Reactions",
            keywords: ["lol", "lmao", "rofl", "haha", "funny", "cry", "tears", "weak"],
            symbol: "😂",
            caption: "SO REAL",
            top: "#0284C7",
            bottom: "#2563EB",
            accent: "#FDE047",
            rotation: 3
        ),
        make(
            id: "builtin-sob",
            title: "Actually Crying",
            pack: "Reactions",
            keywords: ["cry", "crying", "sob", "sad", "pain", "please", "pls", "beg", "emotional", "tears"],
            symbol: "😭",
            caption: "NOOOO",
            top: "#1D4ED8",
            bottom: "#0EA5E9",
            accent: "#BAE6FD",
            rotation: -3
        ),
        make(
            id: "builtin-fire",
            title: "Pure Fire",
            pack: "Reactions",
            keywords: ["fire", "lit", "hot", "heat", "cooked", "cooking", "banger", "crazy", "insane", "sick"],
            symbol: "🔥",
            caption: "SO FIRE",
            top: "#DC2626",
            bottom: "#F97316",
            accent: "#FEF08A",
            rotation: 4
        ),
        make(
            id: "builtin-shock",
            title: "No Way",
            pack: "Reactions",
            keywords: ["what", "wtf", "shock", "shocked", "no way", "wait", "huh", "omg", "whoa", "shook"],
            symbol: "😱",
            caption: "NO WAY",
            top: "#7C3AED",
            bottom: "#EC4899",
            accent: "#FDE047",
            rotation: -5
        ),
        make(
            id: "builtin-bruh",
            title: "Bruh",
            pack: "Reactions",
            keywords: ["bruh", "bro", "seriously", "really", "stare", "moai", "awkward", "silent", "okay"],
            symbol: "🗿",
            caption: "BRUH.",
            top: "#334155",
            bottom: "#0F172A",
            accent: "#94A3B8",
            rotation: 2
        ),
        make(
            id: "builtin-sus",
            title: "Side Eye",
            pack: "Reactions",
            keywords: ["sus", "side eye", "hmm", "wait", "watching", "eyes", "tea", "drama", "spill", "curious"],
            symbol: "👀",
            caption: "SIDE EYE",
            top: "#0F766E",
            bottom: "#115E59",
            accent: "#5EEAD4",
            rotation: -2
        ),
        make(
            id: "builtin-mindblown",
            title: "Mind Blown",
            pack: "Reactions",
            keywords: ["wow", "mind blown", "mindblown", "genius", "smart", "whoa", "insane", "crazy", "plot twist"],
            symbol: "🤯",
            caption: "MIND BLOWN",
            top: "#EA580C",
            bottom: "#DB2777",
            accent: "#FEF08A",
            rotation: 3
        ),
        make(
            id: "builtin-clown",
            title: "Clown Behavior",
            pack: "Reactions",
            keywords: ["clown", "fool", "jk", "joking", "dumb", "oops", "my bad", "delulu", "delusional"],
            symbol: "🤡",
            caption: "DELULU",
            top: "#E11D48",
            bottom: "#FB7185",
            accent: "#FEF08A",
            rotation: -4
        ),
        make(
            id: "builtin-sweat",
            title: "Nervous Sweat",
            pack: "Reactions",
            keywords: ["nervous", "sweat", "oops", "sorry", "uh oh", "awkward", "yikes", "oof", "mb", "my bad"],
            symbol: "😅",
            caption: "OOPS...",
            top: "#0369A1",
            bottom: "#38BDF8",
            accent: "#FDE047",
            rotation: 4
        ),
        make(
            id: "builtin-rage",
            title: "Mad",
            pack: "Reactions",
            keywords: ["mad", "angry", "rage", "furious", "annoyed", "ugh", "hate", "stop", "fight"],
            symbol: "🤬",
            caption: "NOT OKAY",
            top: "#991B1B",
            bottom: "#EF4444",
            accent: "#FDE047",
            rotation: -4
        ),

        // MARK: - Hype & Replies
        make(
            id: "builtin-bet",
            title: "Bet",
            pack: "Replies",
            keywords: ["bet", "ok", "okay", "yes", "yep", "sure", "down", "deal", "cool", "got it", "say less"],
            symbol: "🫡",
            caption: "SAY LESS",
            top: "#059669",
            bottom: "#10B981",
            accent: "#D1FAE5",
            rotation: 3
        ),
        make(
            id: "builtin-facts",
            title: "100% Facts",
            pack: "Replies",
            keywords: ["facts", "true", "real", "100", "agree", "fr", "for real", "on god", "valid", "based"],
            symbol: "💯",
            caption: "PURE FACTS",
            top: "#B91C1C",
            bottom: "#EF4444",
            accent: "#FFFFFF",
            rotation: -3
        ),
        make(
            id: "builtin-slay",
            title: "Slay",
            pack: "Replies",
            keywords: ["slay", "queen", "king", "icon", "iconic", "pretty", "gorgeous", "ate", "sparkle", "period"],
            symbol: "✨",
            caption: "ATE THAT",
            top: "#A21CAF",
            bottom: "#EC4899",
            accent: "#FEF08A",
            rotation: 4
        ),
        make(
            id: "builtin-chef-kiss",
            title: "Chef's Kiss",
            pack: "Replies",
            keywords: ["perfect", "chef", "nice", "good", "amazing", "awesome", "love it", "immaculate", "elite"],
            symbol: "🤌",
            caption: "PERFECTION",
            top: "#D97706",
            bottom: "#F59E0B",
            accent: "#FEF3C7",
            rotation: -2
        ),
        make(
            id: "builtin-clap",
            title: "GG Clap",
            pack: "Replies",
            keywords: ["gg", "clap", "congrats", "win", "winner", "proud", "bravo", "nice", "good job", "yay"],
            symbol: "👏",
            caption: "BIG W",
            top: "#16A34A",
            bottom: "#22C55E",
            accent: "#FEF08A",
            rotation: 3
        ),
        make(
            id: "builtin-nope",
            title: "Hard Pass",
            pack: "Replies",
            keywords: ["no", "nope", "nah", "pass", "never", "stop", "cancel", "decline"],
            symbol: "🙅",
            caption: "HARD PASS",
            top: "#BE123C",
            bottom: "#E11D48",
            accent: "#FECDD3",
            rotation: -4
        ),
        make(
            id: "builtin-hi",
            title: "Hey Bestie",
            pack: "Replies",
            keywords: ["hi", "hey", "hello", "yo", "sup", "what's up", "gm", "good morning", "morning"],
            symbol: "👋",
            caption: "HEYYY!",
            top: "#F59E0B",
            bottom: "#F97316",
            accent: "#FEF08A",
            rotation: 5
        ),
        make(
            id: "builtin-bye",
            title: "I'm Out",
            pack: "Replies",
            keywords: ["bye", "cya", "later", "peace", "out", "gn", "goodnight", "night", "leaving"],
            symbol: "✌️",
            caption: "PEACE OUT",
            top: "#4F46E5",
            bottom: "#7C3AED",
            accent: "#C4B5FD",
            rotation: -3
        ),

        // MARK: - Love & Cute
        make(
            id: "builtin-love",
            title: "So Much Love",
            pack: "Love & Cute",
            keywords: ["love", "heart", "ily", "miss you", "crush", "sweet", "aww", "cute", "adore", "xoxo"],
            symbol: "💖",
            caption: "LOVE U",
            top: "#DB2777",
            bottom: "#F43F5E",
            accent: "#FBCFE8",
            rotation: 4
        ),
        make(
            id: "builtin-cat",
            title: "Cute Cat",
            pack: "Love & Cute",
            keywords: ["cat", "kitty", "cute", "aww", "meow", "soft", "pet", "pls", "please", "pookie"],
            symbol: "🐱",
            caption: "MEOW :3",
            top: "#FB7185",
            bottom: "#F472B6",
            accent: "#FEF3C7",
            rotation: -4
        ),
        make(
            id: "builtin-pleading",
            title: "Pretty Please",
            pack: "Love & Cute",
            keywords: ["please", "pls", "plz", "beg", "cute", "puppy", "want", "need", "sorry", "forgive"],
            symbol: "🥺",
            caption: "PLS??",
            top: "#EC4899",
            bottom: "#8B5CF6",
            accent: "#FDE047",
            rotation: 3
        ),
        make(
            id: "builtin-hug",
            title: "Big Hug",
            pack: "Love & Cute",
            keywords: ["hug", "comfort", "there there", "bestie", "miss", "aww", "care", "sweet"],
            symbol: "🫂",
            caption: "BIG HUG",
            top: "#0EA5E9",
            bottom: "#6366F1",
            accent: "#E0F2FE",
            rotation: -2
        ),

        // MARK: - Daily Vibes
        make(
            id: "builtin-coffee",
            title: "Need Coffee",
            pack: "Daily Vibes",
            keywords: ["coffee", "cafe", "morning", "gm", "tired", "awake", "work", "latte", "matcha", "caffeine"],
            symbol: "☕️",
            caption: "NEED COFFEE",
            top: "#78350F",
            bottom: "#B45309",
            accent: "#FDE68A",
            rotation: 3
        ),
        make(
            id: "builtin-sleep",
            title: "Sleepy Mode",
            pack: "Daily Vibes",
            keywords: ["sleep", "sleepy", "tired", "exhausted", "nap", "bed", "gn", "goodnight", "zzz", "done"],
            symbol: "😴",
            caption: "SLEEPY",
            top: "#1E3A8A",
            bottom: "#312E81",
            accent: "#A5B4FC",
            rotation: -4
        ),
        make(
            id: "builtin-party",
            title: "Let's Go!",
            pack: "Daily Vibes",
            keywords: ["party", "celebrate", "lets go", "let's go", "birthday", "hype", "friday", "weekend", "yay", "woohoo"],
            symbol: "🎉",
            caption: "LET'S GO!",
            top: "#7C3AED",
            bottom: "#2563EB",
            accent: "#FDE047",
            rotation: 5
        ),
        make(
            id: "builtin-ghost",
            title: "Ghosting",
            pack: "Daily Vibes",
            keywords: ["ghost", "rip", "boo", "gone", "vanish", "ignored", "quiet", "spooky"],
            symbol: "👻",
            caption: "GHOSTED",
            top: "#374151",
            bottom: "#6B21A8",
            accent: "#E9D5FF",
            rotation: -3
        ),
        make(
            id: "builtin-money",
            title: "Secured the Bag",
            pack: "Daily Vibes",
            keywords: ["money", "rich", "cash", "payday", "bag", "expensive", "broke", "buy", "shopping"],
            symbol: "💸",
            caption: "PAID",
            top: "#15803D",
            bottom: "#059669",
            accent: "#BBF7D0",
            rotation: 4
        ),
        make(
            id: "builtin-hungry",
            title: "Feed Me",
            pack: "Daily Vibes",
            keywords: ["hungry", "food", "eat", "dinner", "lunch", "pizza", "snack", "starving", "craving"],
            symbol: "🍕",
            caption: "FEED ME",
            top: "#EA580C",
            bottom: "#DC2626",
            accent: "#FEF08A",
            rotation: -3
        ),
        make(
            id: "builtin-vibe",
            title: "Just Vibing",
            pack: "Daily Vibes",
            keywords: ["vibe", "vibing", "chill", "music", "song", "mood", "relax", "cool", "listen"],
            symbol: "🎧",
            caption: "VIBING",
            top: "#0D9488",
            bottom: "#2563EB",
            accent: "#99F6E4",
            rotation: 3
        ),
        make(
            id: "builtin-busy",
            title: "Locked In",
            pack: "Daily Vibes",
            keywords: ["busy", "work", "working", "study", "focus", "grind", "locked in", "brb", "meeting"],
            symbol: "💻",
            caption: "LOCKED IN",
            top: "#0F172A",
            bottom: "#1E40AF",
            accent: "#38BDF8",
            rotation: -2
        )
    ]

    private static func make(
        id: String,
        title: String,
        pack: String,
        keywords: [String],
        symbol: String,
        caption: String,
        top: String,
        bottom: String,
        accent: String,
        rotation: Double
    ) -> StickerItem {
        StickerItem(
            id: id,
            title: title,
            keywords: keywords,
            packName: pack,
            isBuiltIn: true,
            isFavorite: false,
            usageCount: 0,
            lastUsedAt: nil,
            createdAt: Date(timeIntervalSince1970: 1_700_000_000),
            style: StickerStyle(
                symbol: symbol,
                caption: caption,
                topHex: top,
                bottomHex: bottom,
                accentHex: accent,
                rotationDegrees: rotation
            ),
            customImageFilename: nil
        )
    }
}
