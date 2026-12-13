// Cambridge International AS & A Level Biology 9700 · A Level topics 12–15.

export default [
  { n: "12", t: "Energy and respiration",
    parts: ["12.1 Energy", "12.2 Respiration"],
    q: [
      ["ATP is a good energy currency because it…", ["Releases energy in small, usable amounts and is quickly regenerated", "Stores large amounts of energy for a long time", "Can leave the cell easily", "Is insoluble"], 0, "Hydrolysis to ADP + Pi releases about 30.5 kJ mol⁻¹."],
      ["Which respiratory substrate releases the most energy per gram?", ["Lipid", "Carbohydrate", "Protein", "They are all equal"], 0, "Lipids have more hydrogen atoms, so more reduced NAD/FAD and more ATP."],
      ["The respiratory quotient (RQ) is…", ["CO₂ produced ÷ O₂ used", "O₂ used ÷ CO₂ produced", "ATP made ÷ glucose used", "Energy released ÷ mass"], 0, "RQ ≈ 1.0 carbohydrate, 0.7 lipid, 0.9 protein."],
      ["Glycolysis takes place in the…", ["Cytoplasm", "Mitochondrial matrix", "Inner mitochondrial membrane", "Nucleus"], 0, "Glucose → 2 pyruvate, net 2 ATP and 2 reduced NAD."],
      ["The link reaction produces…", ["Acetyl coenzyme A, CO₂ and reduced NAD", "ATP and lactate", "Glucose from pyruvate and carbon dioxide", "Oxygen"], 0, "Pyruvate is decarboxylated and dehydrogenated in the matrix."],
      ["The final electron acceptor in oxidative phosphorylation is…", ["Oxygen", "NAD", "Pyruvate", "Carbon dioxide"], 0, "It combines with electrons and H⁺ to form water."],
      ["ATP synthase makes ATP as…", ["Protons diffuse back into the matrix through it (chemiosmosis)", "Electrons pass through it", "Glucose binds to it and is broken down into pyruvate", "Oxygen is reduced"], 0, "The proton gradient comes from energy released along the electron transport chain."],
      ["In anaerobic respiration in mammals, pyruvate is converted to…", ["Lactate, regenerating NAD", "Ethanol and CO₂", "Acetyl CoA, which enters the Krebs cycle", "Glucose"], 0, "Yeast and plants make ethanol + CO₂ instead. Both allow glycolysis to continue."]],
    notes: [
`## Why organisms need energy
Active transport, anabolic reactions (making proteins, DNA), movement, nerve impulses, keeping body temperature.

## ATP
Adenine + ribose + 3 phosphates. **ATP → ADP + Pi** releases energy in small manageable amounts; it's soluble, moves easily in the cell, and is quickly regenerated.
Made by:
- **Substrate-linked phosphorylation** (in glycolysis and Krebs cycle, directly).
- **Chemiosmosis** (ATP synthase, using a proton gradient): in mitochondria and chloroplasts.

## Respiratory substrates
| Substrate | Energy (kJ g⁻¹) | RQ |
|---|---|---|
| Carbohydrate | ~16 | 1.0 |
| Lipid | ~39 | ~0.7 |
| Protein | ~17 | ~0.9 |
Lipids release most energy because they contain more **hydrogen** → more reduced NAD → more ATP.

**RQ = CO₂ produced ÷ O₂ used**. Measure with a **respirometer** (KOH/soda lime absorbs CO₂; the bead moves as O₂ is used).`,
`## Stages of aerobic respiration
| Stage | Where | Main products per glucose |
|---|---|---|
| **Glycolysis** | Cytoplasm | Glucose phosphorylated (2 ATP used) → split into 2 triose phosphate → 2 **pyruvate**; net **2 ATP**, **2 reduced NAD** |
| **Link reaction** | Matrix | Pyruvate → **acetyl CoA** + CO₂ + reduced NAD (×2) |
| **Krebs cycle** | Matrix | Acetyl (2C) + oxaloacetate (4C) → citrate (6C) → back to 4C; per turn: 2 CO₂, 3 reduced NAD, 1 reduced FAD, 1 ATP |
| **Oxidative phosphorylation** | Inner membrane (cristae) | Most ATP |

## Oxidative phosphorylation
1. Reduced NAD and FAD give **electrons** to the **electron transport chain**.
2. Energy released pumps **H⁺** into the intermembrane space → proton gradient.
3. H⁺ diffuse back through **ATP synthase** → ADP + Pi → ATP (**chemiosmosis**).
4. **Oxygen** is the final electron acceptor → water.
Mitochondria: folded **cristae** (large surface for ETC and ATP synthase).

## Anaerobic respiration
No O₂ → ETC stops → reduced NAD builds up. NAD is regenerated so glycolysis can continue (2 ATP only):
- **Mammals**: pyruvate → **lactate** (oxygen debt later).
- **Yeast/plants**: pyruvate → **ethanol** + CO₂.
**Rice** in flooded fields: **aerenchyma** (air spaces) carry O₂ to roots; roots tolerate ethanol (more alcohol dehydrogenase).

## Practicals
Redox indicators **DCPIP** or **methylene blue** (decolourise when reduced) show the rate of respiration in yeast at different temperatures or substrates.`]},

  { n: "13", t: "Photosynthesis",
    parts: ["13.1 Photosynthesis as an energy transfer process", "13.2 Investigation of limiting factors"],
    q: [
      ["The light-dependent reactions take place on the…", ["Thylakoid membranes", "Stroma", "Outer chloroplast membrane", "Cytoplasm"], 0, "Photosystems, the electron transport chain and ATP synthase are in the thylakoids."],
      ["Photolysis of water produces…", ["Electrons, H⁺ and oxygen", "Glucose", "Carbon dioxide and reduced NADP", "ATP directly"], 0, "Electrons replace those lost from photosystem II."],
      ["Cyclic photophosphorylation produces…", ["ATP only", "ATP and reduced NADP", "Reduced NADP only", "Oxygen and ATP"], 0, "Only PSI is involved, and electrons return to it."],
      ["The enzyme that fixes CO₂ in the Calvin cycle is…", ["Rubisco", "ATP synthase", "Carbonic anhydrase", "DNA polymerase"], 0, "CO₂ + RuBP → 2 GP."],
      ["ATP and reduced NADP are used in the Calvin cycle to…", ["Reduce GP to triose phosphate", "Split water", "Make chlorophyll", "Fix carbon dioxide to RuBP using rubisco"], 0, "Some TP makes glucose and other molecules; the rest regenerates RuBP."],
      ["An absorption spectrum shows…", ["How much light of each wavelength a pigment absorbs", "The rate of photosynthesis at each wavelength of light", "How fast oxygen is made", "Pigment colours on a chromatogram"], 0, "An action spectrum shows the rate of photosynthesis at each wavelength."],
      ["Rf in paper chromatography is…", ["Distance moved by the pigment ÷ distance moved by the solvent", "Distance moved by the solvent ÷ distance moved by the pigment", "Time taken to separate", "Number of pigments"], 0, "Each pigment has a characteristic Rf in a given solvent."],
      ["A limiting factor is…", ["The factor in shortest supply that limits the rate", "Always light intensity", "The fastest step of a process", "Something that only affects the rate of respiration in leaves"], 0, "Increasing it increases the rate; increasing others doesn't."]],
    notes: [
`## Chloroplast
Double membrane; **thylakoids** stacked in **grana** (light-dependent reactions: pigments, ETC, ATP synthase); **stroma** (Calvin cycle enzymes, starch grains, lipid droplets, circular DNA, 70S ribosomes).

## Pigments
Chlorophyll a and b, carotene and xanthophyll arranged in **photosystems** (light-harvesting clusters, with chlorophyll a at the **reaction centre**). Separate them by **chromatography**: **Rf = distance by pigment ÷ distance by solvent**.
**Absorption spectrum** = light absorbed per wavelength; **action spectrum** = rate of photosynthesis per wavelength (peaks in blue and red).

## Light-dependent reactions (thylakoids)
**Non-cyclic photophosphorylation** (PSII and PSI):
1. Light excites electrons in **PSII** → electron transport chain → energy pumps H⁺ → **ATP** by chemiosmosis.
2. **Photolysis**: H₂O → 2H⁺ + 2e⁻ + ½O₂ replaces PSII's electrons. O₂ is the by-product.
3. Light excites electrons in **PSI** → used with H⁺ to reduce **NADP** → **reduced NADP**.
**Cyclic** (PSI only): electrons return to PSI → **ATP only**, no NADP reduced, no O₂.

## Light-independent reactions: Calvin cycle (stroma)
1. **Rubisco** fixes CO₂ to **RuBP** (5C) → 2 **GP** (3C).
2. GP is reduced to **triose phosphate (TP)** using ATP and reduced NADP.
3. Most TP regenerates RuBP (using ATP); some makes glucose, sucrose, starch, cellulose, amino acids and lipids.`,
`## Limiting factors
Rate depends on **light intensity**, **CO₂ concentration** and **temperature**. The factor in shortest supply limits the rate; on a graph, where the line levels off another factor has become limiting.
Growers use this: greenhouses with extra lighting, paraffin heaters (CO₂ + heat), keeping temperature near the optimum.

## Investigations
- **Aquatic plants** (e.g. *Elodea*/*Cabomba*): count bubbles or measure O₂ volume (photosynthometer) at different light intensities (lamp distance; light intensity ∝ 1/d²), CO₂ (NaHCO₃) or temperatures. Control the other factors.
- **DCPIP + chloroplast suspension**: DCPIP is blue and turns colourless when reduced by electrons from the light-dependent reactions (the **Hill reaction**). Faster decolourisation = faster light-dependent reactions. Use a colorimeter for numbers.
- Leaf discs that float as they photosynthesise.`]},

  { n: "14", t: "Homeostasis",
    parts: ["14.1 Homeostasis in mammals", "14.2 Homeostasis in plants"],
    q: [
      ["Negative feedback…", ["Reverses a change, returning a value to its set point", "Increases a change further, moving it away from the set point", "Only occurs in plants", "Has no receptors"], 0, "Example: blood glucose control by insulin and glucagon."],
      ["Urea is made in the liver by…", ["Deamination of excess amino acids", "Hydrolysis of glycogen", "Respiration of glucose in liver cells", "Filtering blood"], 0, "The amine group becomes ammonia, then is converted to less toxic urea in the ornithine cycle."],
      ["Ultrafiltration in the glomerulus happens because…", ["The afferent arteriole is wider than the efferent, creating high pressure", "Active transport pumps water out", "The loop of Henle concentrates the blood before it reaches the glomerulus", "ADH opens pores"], 0, "Small molecules pass through endothelium pores, the basement membrane and podocytes."],
      ["Most selective reabsorption occurs in the…", ["Proximal convoluted tubule", "Collecting duct", "Glomerulus", "Bladder"], 0, "All glucose and amino acids, plus most water and ions. Cells have microvilli and many mitochondria."],
      ["ADH increases water reabsorption by…", ["Causing aquaporins to be inserted into collecting duct membranes", "Increasing glomerular filtration", "Breaking down urea", "Closing the loop of Henle so less water reaches the collecting duct"], 0, "Released from the posterior pituitary when blood water potential is low."],
      ["When blood glucose rises, the pancreas releases…", ["Insulin from β cells", "Glucagon from α cells", "Adrenaline", "ADH"], 0, "Insulin increases glucose uptake and glycogenesis."],
      ["Glucagon works through a second messenger, which is…", ["cAMP, activating an enzyme cascade", "Insulin", "Glycogen, which binds to receptors on liver cell membranes", "Calcium carbonate"], 0, "The cascade amplifies the signal, activating glycogen phosphorylase."],
      ["Abscisic acid causes stomata to close by…", ["Triggering Ca²⁺ entry, so ions leave guard cells and they lose water", "Pumping K⁺ into guard cells", "Increasing guard cell turgor so the cells bend and the pore closes", "Breaking down chlorophyll"], 0, "Ca²⁺ acts as a second messenger in the guard cells."]],
    notes: [
`## Homeostasis
Keeping the internal environment (temperature, blood glucose, water potential, pH) within narrow limits. **Negative feedback**: receptor detects a change → coordinator → effector reverses it.

## Excretion and the kidney
- Excess amino acids are **deaminated** in the liver → ammonia → **urea**. Urea and CO₂ are the main excretory products.
- Kidney: cortex, medulla, pelvis, ureter. **Nephron**: Bowman's capsule, glomerulus, proximal convoluted tubule (PCT), loop of Henle, distal convoluted tubule (DCT), collecting duct.

## Making urine
1. **Ultrafiltration** (glomerulus): afferent arteriole wider than efferent → high pressure; filtrate passes capillary endothelium pores, **basement membrane** (the filter) and **podocytes**. Proteins and cells stay in the blood.
2. **Selective reabsorption** (PCT): **all glucose and amino acids** (co-transport with Na⁺), most water and ions. Cells have **microvilli** and many **mitochondria**.
3. Loop of Henle makes the medulla's water potential very low so water can be reabsorbed from the collecting duct.

## Osmoregulation (ADH)
Low blood water potential detected by **osmoreceptors** in the hypothalamus → posterior pituitary releases **ADH** → collecting duct cells insert **aquaporins** → more water reabsorbed → small volume of concentrated urine.

## Blood glucose
| High glucose | Low glucose |
|---|---|
| β cells release **insulin** | α cells release **glucagon** |
| More GLUT4 transporters → uptake into muscle/liver; **glycogenesis**; respiration | **Glycogenolysis**, **gluconeogenesis** |
**Glucagon** binds a receptor → G protein → adenylyl cyclase → **cAMP** (second messenger) → protein kinase **cascade** → amplified response.
**Test strips** and **biosensors** use glucose oxidase to measure glucose in urine/blood.`,
`## Stomata
Open when **guard cells** take in water and become turgid; close when they lose it. Usually open by day (light) and close at night: a balance between taking in CO₂ and losing water.

## Opening
K⁺ ions pumped into guard cells (driven by a proton pump using ATP) → lower water potential → water enters → turgid → pore opens (thicker inner wall makes them bend).

## Abscisic acid (ABA): closing in drought
1. Water stress → ABA made.
2. ABA binds guard cell receptors → **Ca²⁺** enters (second messenger).
3. Ion channels open → K⁺ and other ions leave → water potential rises → water leaves → guard cells flaccid → **stomata close** → less water lost.`]},

  { n: "15", t: "Control and coordination",
    parts: ["15.1 Control and coordination in mammals", "15.2 Control and coordination in plants"],
    q: [
      ["Compared with the endocrine system, the nervous system…", ["Is faster and more localised", "Uses hormones in the blood", "Has longer-lasting effects", "Is slower and widespread across many organs"], 0, "Nerve impulses travel along neurones to specific effectors."],
      ["The resting potential of about −70 mV is maintained by…", ["The sodium–potassium pump and more K⁺ leaking out", "Sodium ions leaking in faster than they are pumped out", "Calcium channels", "Acetylcholine"], 0, "3 Na⁺ pumped out for every 2 K⁺ in; membranes are more permeable to K⁺."],
      ["Depolarisation is caused by…", ["Voltage-gated Na⁺ channels opening and Na⁺ diffusing in", "K⁺ diffusing out", "The Na⁺/K⁺ pump moving three sodium ions into the axon", "Cl⁻ entering"], 0, "Once the threshold is reached, an action potential always fires (all-or-nothing)."],
      ["Saltatory conduction is faster because…", ["Action potentials jump between nodes of Ranvier", "The axon has no membrane", "More neurotransmitter is released at every node along the axon", "Impulses travel in both directions"], 0, "The myelin sheath insulates the axon between nodes."],
      ["At a cholinergic synapse, Ca²⁺ entering the presynaptic knob causes…", ["Vesicles of acetylcholine to fuse with the membrane", "Acetylcholine to be broken down", "The postsynaptic membrane to repolarise immediately", "Na⁺ to leave"], 0, "ACh diffuses across the cleft and binds receptors on the postsynaptic membrane."],
      ["Acetylcholinesterase…", ["Breaks down acetylcholine in the synaptic cleft", "Makes acetylcholine in the presynaptic knob from choline and acetate", "Opens calcium channels", "Forms myelin"], 0, "This stops continuous stimulation; products are recycled."],
      ["During muscle contraction…", ["Myosin heads bind to actin and pull it, so sarcomeres shorten", "Actin and myosin filaments themselves get shorter", "The A band gets shorter", "Calcium is pumped out of the cytoplasm"], 0, "The sliding filament model: the I band and H zone shorten, the A band stays the same."],
      ["Auxin causes cell elongation by…", ["Stimulating proton pumps, acidifying the cell wall so it loosens", "Breaking down DELLA proteins", "Closing stomata", "Stopping mitosis in the cells just behind the shoot tip"], 0, "The acid growth hypothesis: expansins work best at low pH."]],
    notes: [
`## Nervous vs endocrine
| Nervous | Endocrine |
|---|---|
| Electrical impulses along neurones | Hormones in the blood |
| Fast, short-lived, localised | Slower, longer-lasting, widespread |

## Neurones
**Sensory**, **relay** (intermediate) and **motor** neurones. A **reflex arc**: receptor → sensory → relay → motor → effector. **Myelin sheath** (Schwann cells) with **nodes of Ranvier**.

## Resting and action potentials
- **Resting potential** (−70 mV): Na⁺/K⁺ pump (3 Na⁺ out, 2 K⁺ in); more K⁺ channels open, so K⁺ leaks out.
- **Depolarisation**: stimulus reaches **threshold** → voltage-gated **Na⁺** channels open → Na⁺ rushes in → +30 mV.
- **Repolarisation**: Na⁺ channels close, **K⁺** channels open → K⁺ out.
- **Hyperpolarisation** then back to resting. **Refractory period**: no new action potential → impulses travel one way and are separate.
- **All-or-nothing**: stronger stimuli = **more frequent** impulses, not bigger ones.
- **Saltatory conduction**: impulses jump node to node → much faster. Larger diameter is also faster.

## Cholinergic synapse
1. Action potential arrives → voltage-gated **Ca²⁺** channels open → Ca²⁺ in.
2. Vesicles release **acetylcholine (ACh)** by exocytosis.
3. ACh diffuses across the cleft, binds receptors → Na⁺ channels open → postsynaptic depolarisation.
4. **Acetylcholinesterase** breaks ACh down; products recycled.
Synapses make transmission one-way and allow integration (summation).

## Muscle
**Neuromuscular junction** works like a synapse → action potential spreads along the sarcolemma and T-tubules → **Ca²⁺ released** from the sarcoplasmic reticulum → binds troponin → tropomyosin moves → **myosin heads bind actin**, pivot, pull (power stroke), ATP detaches them → **sarcomere shortens** (sliding filament model).`,
`## Fast plant responses: Venus fly trap
Prey touches **sensitive hairs** twice → action potentials (electrical signals) → H⁺ pumped and water moves → the lobes change shape rapidly and snap shut. Digestive enzymes then break down the prey.

## Auxin and elongation
**Auxin (IAA)** is made in shoot tips → stimulates **proton pumps** → H⁺ into the cell wall → low pH activates **expansins** → loosen the wall → the cell takes in water and **elongates** (the **acid growth** hypothesis).

## Gibberellin and germination (barley)
1. Seed absorbs water → embryo releases **gibberellin**.
2. Gibberellin causes **DELLA proteins** to be broken down, so transcription factors are free.
3. The **aleurone layer** makes **amylase** → starch in the endosperm → maltose → glucose → energy for the growing embryo.`]},
];
