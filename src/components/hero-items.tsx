// Doomsday Heroes: an original hero pack for the blocky avatar (our own characters, art and names).
// Each hero has a mask (face_acc slot) and a suit (suit slot); the four strongest also have a back item.
// Drawn in the same 100×100 box as BlockyAvatar: head x29–71 / y14–56 (eyes x39–44 and x56–61, y30–38),
// torso x31–69 / y56–84, arms x18–31 and x69–82 / y58–86 (hands from y80), legs x36–49 and x51–64 / y82–100.
// Prices live in the database (shop_items, data.pack = "doomsday"); this file is the art and the hero cards.
import type { ReactNode } from "react";
import { Px } from "@/components/pixel-items";

export type HeroTier = "doomsday" | "legendary" | "hero";
export type Hero = {
  id: string; name: string; tier: HeroTier; power: string; blurb: string;
  bg: string;                    // card background behind the full-set preview
  glow: string;                  // accent colour for the card
  set: { face_acc: string; suit: string; back?: string };
};

export const HEROES: Hero[] = [
  { id: "warden", name: "The Doomsday Warden", tier: "doomsday", power: "Holds back the final hour",
    blurb: "Obsidian armour cracked with ember light. While the hourglass on its chest still runs, the deadline cannot fall.",
    bg: "#f59e0b", glow: "#f97316", set: { face_acc: "warden_helm", suit: "warden_armour", back: "warden_cloak" } },
  { id: "anvilstar", name: "Anvilstar", tier: "legendary", power: "Forges starlight into armour",
    blurb: "Catches falling stars and shapes them on a pocket anvil. The suit still glows from the last one.",
    bg: "#fde68a", glow: "#fbbf24", set: { face_acc: "anvilstar_visor", suit: "anvilstar_suit", back: "anvilstar_mantle" } },
  { id: "riftwalker", name: "Riftwalker", tier: "legendary", power: "Steps through tears in space",
    blurb: "Opens a rift, walks through, arrives early. Has never once been late to a lesson.",
    bg: "#99f6e4", glow: "#2dd4bf", set: { face_acc: "riftwalker_cowl", suit: "riftwalker_suit", back: "riftwalker_portal" } },
  { id: "tidebreaker", name: "Tidebreaker", tier: "legendary", power: "Turns back the tide",
    blurb: "Splits a wave down the middle with one hand. Swims the reef at dawn, revises at dusk.",
    bg: "#fecdd3", glow: "#fb7185", set: { face_acc: "tidebreaker_mask", suit: "tidebreaker_suit", back: "tidebreaker_cape" } },
  { id: "voltfox", name: "Voltfox", tier: "hero", power: "Quick as a spark",
    blurb: "Sly, fast and always charged. Every right answer adds a little more voltage.",
    bg: "#a7f3d0", glow: "#34d399", set: { face_acc: "voltfox_mask", suit: "voltfox_suit" } },
  { id: "bytefire", name: "Bytefire", tier: "hero", power: "Codes in flames",
    blurb: "Writes programs that burn bugs on contact. The visor shows the code scrolling past.",
    bg: "#f5d0fe", glow: "#e879f9", set: { face_acc: "bytefire_visor", suit: "bytefire_suit" } },
  { id: "gearjack", name: "Gearjack", tier: "hero", power: "A gadget for every problem",
    blurb: "Builds a machine to fix it, then a better machine to fix the first one.",
    bg: "#fef3c7", glow: "#f59e0b", set: { face_acc: "gearjack_goggles", suit: "gearjack_suit" } },
  { id: "paperstorm", name: "Paperstorm", tier: "hero", power: "A hundred paper cranes",
    blurb: "Folds a flock of paper cranes in a second and sends them flying. Never runs out of paper.",
    bg: "#c7d2fe", glow: "#818cf8", set: { face_acc: "paperstorm_mask", suit: "paperstorm_suit" } },
];

export const HERO_TIER_LABEL: Record<HeroTier, string> = { doomsday: "Doomsday hero", legendary: "Legendary hero", hero: "Hero" };

// ---------------------------------------------------------------- masks (face_acc slot, drawn over the face)
export const HERO_FACE: Record<string, () => ReactNode> = {
  warden_helm: () => (
    <g>
      <Px x={29} y={11} pal={{ K: "#0c0a09", O: "#1c1917", P: "#292524", Q: "#57534e", E: "#f97316", Y: "#fed7aa", A: "#f59e0b" }} rows={[
        ".....KQQK.....", "..KKOOPPOOKK..", ".KOOOOPPOOOOK.", "KOOEOOPPOOOOOK", "KOOOEOPPOOEOOK", "KQQQQQQQQQQQQK", "KPPPPPPPPPPPPK",
        "KEEYYEEEEYYEEK", "KPPPPPPPPPPPPK", "KOOOOOPPOOOOOK", "KOOOOOPPOEOOOK", "KOEOOOPPOOEOOK", ".KOOOOPPOOOOK.", "..KKOOAAOOKK.."]} />
      <rect x="25" y="32" width="50" height="3" fill="#f97316" opacity="0.35" />
    </g>
  ),
  anvilstar_visor: () => <Px x={29} y={14} pal={{ N: "#1e3a8a", G: "#fbbf24", D: "#b45309", O: "#f97316", W: "#fff7ed" }} rows={[
    ".NNNNNGGNNNNN.", "NNNNNGGGGNNNNN", "NNNNGGGGGGNNNN", "NNNNNGGGGNNNNN", "NNNNNGNNGNNNNN", "DDDDDDDDDDDDDD", "DDOWOODDOOWODD", "DDDDDDDDDDDDDD",
    "N............N", "N............N", ".N..........N."]} />,
  riftwalker_cowl: () => <Px x={26} y={11} pal={{ V: "#5b21b6", D: "#4c1d95", K: "#2e1065", T: "#2dd4bf", L: "#99f6e4" }} rows={[
    "....DDDDDDDD....", "..DDVVVVVVVVDD..", ".DVVVVVVVVVVVVD.", ".DVVVVVVVVVTVVD.", "DVVVVVVVVVTVVVVD", "DVVVVVVVVTVVVVVD", "DVKKKKKKKTKKKKVD",
    "DVKKLLKKTKLLKKVD", "DVKKKKKTKKKKKKVD", "DVV..........VVD", "DV............VD", "DV............VD", ".D............D.", ".D............D.", "..D..........D.."]} />,
  tidebreaker_mask: () => <Px x={23} y={26} pal={{ F: "#fb7185", R: "#e11d48", T: "#0f766e", U: "#115e59", S: "#5eead4" }} rows={[
    "F...TTTTTTTTTT...F", "FF.TTTTTTTTTTTT.FF", "RFFTT..TTTT..TTFFR", ".RFTT..TTTT..TTFR.", "..RTTSTTUUTTSTTR..", "....UUU....UUU...."]} />,
  voltfox_mask: () => <Px x={29} y={2} pal={{ K: "#111827", C: "#1f2937", M: "#34d399", L: "#a7f3d0", W: "#e5e7eb" }} rows={[
    ".K..........K.", ".KK........KK.", ".KMK......KMK.", ".KMMK....KMMK.", "KCCCCCCCCCCCCK", "KCCCCCCCCCCCCK", "KCCCCLCCLCCCCK", "KCCCCCCCCCCCCK",
    "KCMMMCCCCMMMCK", "KCM..MCCM..MCK", "KCM..MCCM..MCK", "KCM..MCCM..MCK", "KCCMMCCCCMMCCK", ".KKCCCWWCCCKK.", "...KKK..KKK..."]} />,
  bytefire_visor: () => <Px x={26} y={24} pal={{ B: "#0f172a", S: "#334155", C: "#22d3ee", M: "#e879f9", P: "#f0abfc" }} rows={[
    "...M...P...M....", ".BBBBBBBBBBBBBB.", "BBBBCCBBBBCCBBBB", "BSBBCCBBBBCCBBSB", "BBBBBBBBBBBBBBBB", ".BMBBBBBBBBBBMB."]} />,
  gearjack_goggles: () => (
    <g>
      <Px x={26} y={26} pal={{ S: "#422006", R: "#b45309", A: "#f59e0b" }} rows={[
        "..RRRRR..RRRRR..", "SSR...RRRR...RSS", "SSR...R..R...RSS", "..R...R..R...R..", "..RARRR..RARRR.."]} />
      <Px x={35} y={29} opacity={0.55} pal={{ L: "#fde68a", H: "#fffbeb" }} rows={["LLH...LLH", "LLL...LLL", "LLL...LLL"]} />
    </g>
  ),
  paperstorm_mask: () => <Px x={26} y={25} pal={{ W: "#f8fafc", G: "#cbd5e1", R: "#ef4444" }} rows={[
    "W..............W", "WW.WWWWWWWWWW.WW", "WWWW..WGGW..WWWW", ".WWW..WGGW..WWW.", "..WRWWWGGWWWRW..", "....WWW..WWW...."]} />,
};

// ---------------------------------------------------------------- suits (suit slot, drawn over the body, under the head)
type SuitSpec = { body: string; shade: string; collar: string; gloves?: string; boots?: string; belt?: string; detail?: () => ReactNode };

function suit(s: SuitSpec) {
  return function Suit() {
    return (
      <g>
        <rect x="36" y="82" width="13" height="18" fill={s.body} />
        <rect x="51" y="82" width="13" height="18" fill={s.body} />
        <rect x="36" y="82" width="3" height="18" fill={s.shade} />
        <rect x="61" y="82" width="3" height="18" fill={s.shade} />
        {s.boots && <><rect x="36" y="93" width="13" height="7" fill={s.boots} /><rect x="51" y="93" width="13" height="7" fill={s.boots} /></>}
        <rect x="18" y="58" width="13" height="22" fill={s.body} />
        <rect x="69" y="58" width="13" height="22" fill={s.body} />
        <rect x="18" y="58" width="3" height="22" fill={s.shade} />
        <rect x="79" y="58" width="3" height="22" fill={s.shade} />
        {s.gloves && <><rect x="18" y="78" width="13" height="8" fill={s.gloves} /><rect x="69" y="78" width="13" height="8" fill={s.gloves} /></>}
        <rect x="31" y="56" width="38" height="28" fill={s.body} />
        <rect x="31" y="56" width="4" height="28" fill={s.shade} />
        <rect x="65" y="56" width="4" height="28" fill={s.shade} />
        <rect x="31" y="56" width="38" height="4" fill={s.collar} />
        {s.belt && <rect x="31" y="79" width="38" height="5" fill={s.belt} />}
        {s.detail?.()}
      </g>
    );
  };
}

const Hourglass = () => <Px x={43} y={61} s={2} pal={{ A: "#f59e0b", S: "#fde68a", K: "#78350f" }} rows={[
  "AAAAAAA", ".KSSSK.", "..KSK..", "...S...", "..K.K..", ".KSSSK.", "AAAAAAA"]} />;

const Cog = ({ x, y }: { x: number; y: number }) => (
  <g transform={`translate(${x} ${y})`}>
    {[0, 45, 90, 135].map((a) => <rect key={a} x={-1.7} y={-7.5} width={3.4} height={15} fill="#f59e0b" transform={`rotate(${a})`} />)}
    <circle r={5.4} fill="#f59e0b" stroke="#b45309" strokeWidth={1} />
    <circle r={2.1} fill="#3f6212" />
  </g>
);

export const HERO_SUITS: Record<string, () => ReactNode> = {
  warden_armour: suit({ body: "#1c1917", shade: "#0c0a09", collar: "#44403c", gloves: "#292524", boots: "#0c0a09", belt: "#0c0a09", detail: () => (
    <g>
      <rect x="14" y="55" width="19" height="8" fill="#292524" /><rect x="67" y="55" width="19" height="8" fill="#292524" />
      <rect x="14" y="62" width="19" height="1.5" fill="#f97316" /><rect x="67" y="62" width="19" height="1.5" fill="#f97316" />
      <rect x="37" y="60" width="26" height="18" fill="#292524" />
      <Hourglass />
      <path d="M33 63 l3 6 l-2 5 l3 5" stroke="#f97316" strokeWidth="1.3" fill="none" />
      <path d="M66 66 l-2 5 l3 4" stroke="#f97316" strokeWidth="1.3" fill="none" />
      <path d="M41 86 l3 5 l-2 4" stroke="#f97316" strokeWidth="1.2" fill="none" />
      <path d="M59 85 l-2 4 l3 5" stroke="#ea580c" strokeWidth="1.2" fill="none" />
      <rect x="18" y="84" width="13" height="1.2" fill="#f97316" /><rect x="69" y="84" width="13" height="1.2" fill="#f97316" />
      <rect x="46" y="79" width="8" height="5" fill="#f59e0b" /><rect x="48" y="80.5" width="4" height="2" fill="#0c0a09" />
    </g>
  ) }),
  anvilstar_suit: suit({ body: "#1e3a8a", shade: "#172554", collar: "#fbbf24", gloves: "#172554", boots: "#172554", belt: "#fbbf24", detail: () => (
    <g>
      <rect x="24" y="58" width="1.5" height="20" fill="#f97316" /><rect x="74.5" y="58" width="1.5" height="20" fill="#f97316" />
      <rect x="42" y="84" width="1.5" height="9" fill="#f97316" /><rect x="56.5" y="84" width="1.5" height="9" fill="#f97316" />
      <Px x={41} y={61} s={2} pal={{ W: "#fff7ed", O: "#f97316", G: "#fbbf24", D: "#b45309" }} rows={[
        "....W....", "...WOW...", "..WOOOW..", "...WOW...", "GGGGGGGG.", ".DGGGGGGG", "...DDD...", "..DDDDD.."]} />
      <rect x="47" y="80" width="6" height="3" fill="#b45309" />
    </g>
  ) }),
  riftwalker_suit: suit({ body: "#5b21b6", shade: "#4c1d95", collar: "#2e1065", gloves: "#2e1065", boots: "#2e1065", belt: "#2e1065", detail: () => (
    <g>
      <path d="M36 58 l7 7 l-3 4 l9 5 l-2 4 l12 3" stroke="#2dd4bf" strokeWidth="3" fill="none" strokeLinejoin="bevel" />
      <path d="M36 58 l7 7 l-3 4 l9 5 l-2 4 l12 3" stroke="#ccfbf1" strokeWidth="1" fill="none" strokeLinejoin="bevel" />
      <rect x="58" y="62" width="2" height="2" fill="#99f6e4" /><rect x="35" y="72" width="2" height="2" fill="#99f6e4" /><rect x="63" y="70" width="1.5" height="1.5" fill="#2dd4bf" />
      <path d="M48 80.5 l2 -1.5 l2 1.5 l-2 1.5z" fill="#2dd4bf" />
    </g>
  ) }),
  tidebreaker_suit: suit({ body: "#0f766e", shade: "#115e59", collar: "#fb7185", gloves: "#115e59", boots: "#115e59", belt: "#e11d48", detail: () => (
    <g>
      <path d="M31 72 q4.75 -5 9.5 0 t9.5 0 t9.5 0 t9.5 0 v4 q-4.75 -5 -9.5 0 t-9.5 0 t-9.5 0 t-9.5 0 z" fill="#fb7185" />
      <path d="M31 70.5 q4.75 -5 9.5 0 t9.5 0 t9.5 0 t9.5 0" stroke="#f0fdfa" strokeWidth="1.2" fill="none" />
      <circle cx="50" cy="63.5" r="3.6" fill="#f0fdfa" /><path d="M47.6 64 q1.2 -2.2 2.4 0 t2.4 0" stroke="#0f766e" strokeWidth="1" fill="none" />
      <path d="M18 76 h13 M69 76 h13" stroke="#fb7185" strokeWidth="1.6" />
      <path d="M36 92 h13 M51 92 h13" stroke="#fb7185" strokeWidth="1.6" />
    </g>
  ) }),
  voltfox_suit: suit({ body: "#1f2937", shade: "#111827", collar: "#34d399", gloves: "#111827", boots: "#111827", detail: () => (
    <g>
      <path d="M44 58 l-5 11 h8 l-5 13 l13 -16 h-8 l5 -8 z" fill="#34d399" />
      <path d="M44.5 60 l-3.5 8 h6" stroke="#d1fae5" strokeWidth="0.9" fill="none" />
      <rect x="18" y="77" width="13" height="1.6" fill="#34d399" /><rect x="69" y="77" width="13" height="1.6" fill="#34d399" />
      <rect x="36" y="92" width="13" height="1.6" fill="#34d399" /><rect x="51" y="92" width="13" height="1.6" fill="#34d399" />
    </g>
  ) }),
  bytefire_suit: suit({ body: "#0f172a", shade: "#020617", collar: "#22d3ee", gloves: "#020617", boots: "#020617", detail: () => (
    <g>
      <path d="M36 62 h6 v6 h5 M64 62 h-5 v9 h-5 M36 78 h8 v-4" stroke="#22d3ee" strokeWidth="1" fill="none" />
      <rect x="46" y="67" width="2" height="2" fill="#22d3ee" /><rect x="53" y="70" width="2" height="2" fill="#22d3ee" /><rect x="43" y="73" width="2" height="2" fill="#22d3ee" />
      <Px x={44} y={62} s={2} pal={{ M: "#e879f9", P: "#f0abfc", C: "#22d3ee" }} rows={[
        "...P..", "..PM..", "..MMP.", ".PMCM.", ".MCCM.", "MMCCMM", ".MMMM."]} />
      <Px x={31} y={80} s={2} pal={{ M: "#e879f9", P: "#f0abfc" }} rows={["M.P.M..M.P..M.M.P.M", "MMMPMMMMMMPMMMMMPMM"]} />
    </g>
  ) }),
  gearjack_suit: suit({ body: "#4d7c0f", shade: "#3f6212", collar: "#78350f", gloves: "#78350f", boots: "#422006", belt: "#78350f", detail: () => (
    <g>
      <rect x="37" y="60" width="26" height="14" fill="#65a30d" opacity="0.45" />
      <Cog x={50} y={67} />
      <rect x="33" y="78" width="6" height="7" fill="#92400e" /><rect x="61" y="78" width="6" height="7" fill="#92400e" />
      <rect x="47" y="80" width="6" height="3" fill="#f59e0b" />
      <rect x="40" y="56" width="3" height="24" fill="#78350f" opacity="0.8" /><rect x="57" y="56" width="3" height="24" fill="#78350f" opacity="0.8" />
    </g>
  ) }),
  paperstorm_suit: suit({ body: "#3730a3", shade: "#312e81", collar: "#f8fafc", gloves: "#f8fafc", boots: "#312e81", detail: () => (
    <g>
      <path d="M35 60 L50 76 L65 60 M35 84 L43 76 M65 84 L57 76" stroke="#ef4444" strokeWidth="1" fill="none" opacity="0.9" />
      <Px x={41} y={62} s={2} pal={{ W: "#f8fafc", G: "#cbd5e1" }} rows={[
        "....W....", "...WW....", "W..WWW..W", ".WWWWWWW.", "..WGWWW..", "...GW...."]} />
      <path d="M36 91 h13 M51 91 h13" stroke="#ef4444" strokeWidth="1.4" />
    </g>
  ) }),
};

// ---------------------------------------------------------------- back items (drawn behind the body)
export const HERO_BACK: Record<string, () => ReactNode> = {
  warden_cloak: () => <Px x={5} y={41} pal={{ C: "#7f1d1d", D: "#450a0a", E: "#f97316", Y: "#fdba74" }} rows={[
    ".....D..................D.....", ".....DD................DD.....", ".....DCD..............DCD.....", ".....DCD..............DCD.....", "....DCCDDDDDDDDDDDDDDDDCCD....", "....DCCCDCCCCCCCCCCCCDCCCD....", "...DCCCCDCCCCCCCCCCCCDCCCCD...", "...DCCCCDCCCCCCCCCCCCDCCCCD...", "..DCCCCCDCCCCCCCCCCCCDCCCCCD..", "..DCCCCCDCCCCCCCCCCCCDCCCCCD..", ".DCCCCCCDCCCCCCCCCCCCDCCCCCCD.", ".DCCCCCCDCCCCCCCCCCCCDCCCCCCD.", "DCCCCCCCDCCCCCCCCCCCCDCCCCCCCD", "DCCECCCCDCCCCCCCCCCCCDCCCCCCCD", "DCCCCCCCDCCCCCCCCCCCCDCCCCECCD", "DECCCCCCDCCCECCCCCCCCDCCCCCCCD", "DCCCCCCCDCCCCCCCCCCCCDCCCCCCED", "EEEEEEEEEEEEEEEEEEEEEEEEEEEEEE", "E.YE.E.EY.E.EE..EE.E.YE.E.EY.E", "Y...E....Y....EE....Y....E...Y"]} />,
  anvilstar_mantle: () => <Px x={5} y={53} pal={{ N: "#1e3a8a", B: "#1d4ed8", G: "#fbbf24", W: "#fff7ed" }} rows={[
    "....GNNNNNNNNNNNNNNNNNNNNG....", "....NNNNNNNNNNNNNNNNNNNNNN....", "...NNNNNNNNNNNNNNNNNNNNNNNN...", "...NGNNNNNNNNNNNNNNNNNNNNNN...", "..NNNNNNNNNNNNNNNNNNNNNNNNNN..", "..NNNNNNNNNNNNNNNNNNNNNNNWNN..", ".NNNNNNNNNNNNNNNNNNNNNNNNNNNN.", ".NWNNNNNNNNNNNNNNNNNNNNNNNNNN.", "NNNNNNNNNNNNNNNNNNNNNNNNNNNGNN", "NNNNNNNNNNNNNNNNNNNNNNNNNNNNNN", "NGNNNNNNNNNNNNNNNNNNNNNNNNNNNN", "NNNNNNNNNNNNNWNNNNNNNNNNNNNNNN", "NNNNNNNNNNNNNNNNNNNNNNNNNNNNWN", "NNNNWNNNNNNNNNNNNNNNNNNNNNNNNN", "GGGGGGGGGGGGGGGGGGGGGGGGGGGGGG", "G.G.G.G.G.G.G.G.G.G.G.G.G.G.G."]} />,
  riftwalker_portal: () => (
    <g>
      <defs><radialGradient id="fb-rift" cx="50%" cy="50%" r="50%"><stop offset="0.55" stopColor="#2e1065" stopOpacity="0.9" /><stop offset="1" stopColor="#4c1d95" stopOpacity="0.4" /></radialGradient></defs>
      <ellipse cx="50" cy="55" rx="44" ry="46" fill="url(#fb-rift)" />
      <ellipse cx="50" cy="55" rx="44" ry="46" fill="none" stroke="#2dd4bf" strokeWidth="4" />
      <ellipse cx="50" cy="55" rx="39" ry="41" fill="none" stroke="#99f6e4" strokeWidth="1" strokeDasharray="6 5" />
      <Px x={8} y={14} s={3} pal={{ T: "#5eead4", L: "#ccfbf1" }} rows={[
        "....L.................T....", "...........................", "T.........................L", "...........................", "...........................",
        ".L.......................T.", "...........................", "...........................", "T..........................", ".........................L.",
        "...........................", "...T...................T..."]} />
    </g>
  ),
  tidebreaker_cape: () => <Px x={5} y={53} pal={{ T: "#0f766e", U: "#115e59", S: "#5eead4", W: "#f0fdfa", F: "#fb7185" }} rows={[
    "....FTTTTTTTTTTTTTTTTTTTTF....", "....TTTTUTTTTTTTTTTTTUTTTT....", "...TTTTTUTTTTTTTTTTTTUTTTTT...", "...TTTTTUTTTTTTTTTTTTUTTTTT...", "..TTTTTTUTTTTTTTTTTTTUTTTTTT..", "..TTTTTTUTTTTTTTTTTTTUTTTTTT..", ".TTTTTTTUTTTTTTTTTTTTUTTTTTTT.", ".TTTTTTTUTTTTTTTTTTTTUTTTTTTT.", "TTTTTTTTUTTTTTTTTTTTTUTTTTTTTT", "TTTTTTTTUTTTTTTTTTTTTUTTTTTTTT", "TTTTTTTTUTTTTTTTTTTTTUTTTTTTTT", "TTTTTTTTUTTTTTTTTTTTTUTTTTTTTT", "TTTTTTTTUTTTTTTTTTTTTUTTTTTTTT", "SSTTTSSTTTSSTTTSSTTTSSTTTSSTTT", "WSSTSWWSSTSWWSSTSWWSSTSWWSSTSW", ".W.WW.W.WW.W.WW.W.WW.W.WW.W.WW"]} />,
};
