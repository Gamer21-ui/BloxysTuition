// AS & A Level Biology 9700 question bank. Fresh questions written in Cambridge style (original, not taken from or copied from past papers).
// One file, two courses: as-biology (topics 1-11, Paper 2 style) and a-biology (topics 12-19, Paper 4 style).
// Built chapter by chapter below; the two objects are filled in as the module loads.

const AS = { course: "as-biology", style: "biology", chapters: {} };
const A = { course: "a-biology", style: "biology", chapters: {} };

export default [AS, A];

// ===================================================================
// AS BIOLOGY
// ===================================================================

AS.chapters["1"] = {
  gaps: "The notes skip SEM vs TEM, the cytoskeleton (microtubules), and how to round magnification and size answers sensibly.",
  quick: `**Must-know definitions**
- **Magnification**: how many times larger the image is than the real object (M = I / A).
- **Resolution**: the ability to distinguish two points that are close together as separate points.
- **TEM**: electrons pass *through* a thin section, giving internal detail (ultrastructure). **SEM**: electrons bounce off the *surface*, giving a 3D image, with lower resolution than TEM.
- **Microtubules**: hollow tubes made of tubulin. They form the spindle, centrioles and the cytoskeleton, and move vesicles around the cell.

**Common mistakes**
- Forgetting to convert units before using M = I / A (mm to µm: multiply by 1000).
- Saying mitochondria "make energy". Write: mitochondria are the site of aerobic respiration, which **releases** energy to make **ATP**.
- Calling ribosomes membrane-bound. They have no membrane, so they are found in prokaryotes too.
- Shading or sketchy lines in drawings.

**Exam technique**
- Show M = I / A, the unit conversion and the answer with a unit. Round to the same number of significant figures as the data.
- "Explain why X can be seen with an electron microscope" needs: size of X, resolution of the light microscope (about 200 nm), and electrons having a shorter wavelength.
- Compare questions: write matching pairs ("prokaryotes have 70S ribosomes, **whereas** eukaryotes have 80S").`,
  questions: [
    {
      id: "as-biology-1-1", part: "1.1", paper: "P2", cmd: "Calculate", marks: 2,
      stem: "An electron micrograph of a liver cell shows a mitochondrion. On the micrograph the mitochondrion is 36 mm long. The magnification is x12 000.",
      q: "Calculate the actual length of the mitochondrion. Give your answer in micrometres (µm).",
      scheme: [
        "1 mark: correct conversion or working, 36 mm = 36 000 µm, A = I / M",
        "1 mark: 3 µm (correct unit needed)",
        "Correct answer with no working scores 2",
      ],
      model: `A = I / M
I = 36 mm = 36 x 1000 = 36 000 µm
A = 36 000 / 12 000 = **3 µm**`,
    },
    {
      id: "as-biology-1-2", part: "1.1", paper: "P2", cmd: "Explain", marks: 3,
      stem: null,
      q: "Ribosomes are about 25 nm in diameter. Explain why ribosomes can be seen with a transmission electron microscope but not with a light microscope.",
      scheme: [
        "1 mark: the resolution of a light microscope is about 200 nm (0.2 µm)",
        "1 mark: ribosomes are smaller than this, so cannot be distinguished / resolved as separate structures (would appear as a blur)",
        "1 mark: electrons have a (much) shorter wavelength than light",
        "1 mark: so TEM resolution is about 0.5 nm (much higher), which is smaller than a ribosome",
        "Max 3. Reject 'light microscope cannot magnify enough' on its own",
      ],
      model: `The limit is **resolution**, not magnification.
- A light microscope has a maximum resolution of about **200 nm**, because it is limited by the **wavelength of light**.
- A ribosome is only about 25 nm across, so it is **smaller than 200 nm** and cannot be resolved; magnifying it more would only give a bigger blur.
- Electrons have a **much shorter wavelength** than light, so a TEM has a resolution of about **0.5 nm**, well below 25 nm, so ribosomes can be seen as separate structures.`,
    },
    {
      id: "as-biology-1-3", part: "1.1", paper: "P2", cmd: "Calculate", marks: 4,
      stem: "Priya, a student in Curepipe, looks at cheek cells using the x40 objective lens. She lines up the eyepiece graticule with a stage micrometer. 25 eyepiece graticule divisions are equal to 0.1 mm on the stage micrometer. One cheek cell measures 15 eyepiece graticule divisions across.",
      q: "(a) Calculate the diameter of the cheek cell in µm. Show your working. [3]\n(b) Priya changes to the x10 objective lens. Explain why she must calibrate the eyepiece graticule again. [1]",
      scheme: [
        "(a) 1 mark: 0.1 mm = 100 µm",
        "(a) 1 mark: one graticule division = 100 / 25 = 4 µm",
        "(a) 1 mark: 15 x 4 = 60 µm",
        "(b) 1 mark: the graticule stays the same size but the specimen is magnified by a different amount, so each graticule division represents a different actual length",
      ],
      model: `(a) Calibrate first, then measure.
- 0.1 mm = 0.1 x 1000 = 100 µm
- 1 graticule division = 100 µm / 25 = **4 µm**
- Cell diameter = 15 x 4 = **60 µm**

(b) The eyepiece graticule is in the eyepiece, so it is **not magnified** by the objective lens, but the specimen is. Changing the objective changes the magnification of the specimen, so **one graticule division now represents a different actual length**.`,
    },
    {
      id: "as-biology-1-4", part: "1.2", paper: "P2", cmd: "Describe", marks: 6,
      stem: "Cells in the salivary glands make and secrete the enzyme amylase.",
      q: "Describe the roles of the organelles involved in making amylase and secreting it out of the cell.",
      scheme: [
        "1 mark: nucleus contains the gene / DNA coding for amylase, transcribed to mRNA",
        "1 mark: mRNA leaves through a nuclear pore",
        "1 mark: (80S) ribosomes on rough ER translate the mRNA / make the polypeptide",
        "1 mark: polypeptide enters the RER (lumen), is folded and transported in the RER",
        "1 mark: vesicles bud off the RER and carry the protein to the Golgi body (fuse with it)",
        "1 mark: Golgi modifies the protein (e.g. adds carbohydrate) and packages it into secretory vesicles",
        "1 mark: vesicles move to the cell surface membrane (along microtubules) and fuse with it, releasing amylase by exocytosis",
        "1 mark: mitochondria provide ATP (for protein synthesis / vesicle movement / exocytosis)",
        "Max 6",
      ],
      model: `Follow the protein through the cell, one organelle at a time:
1. **Nucleus**: the amylase **gene** is transcribed into **mRNA**, which leaves through a **nuclear pore**.
2. **Ribosomes on the rough ER**: translate the mRNA into a **polypeptide**, which enters the RER, where it is folded and transported.
3. **Vesicles** bud off the RER and carry the protein to the **Golgi body**.
4. **Golgi body**: **modifies** the protein (for example adding carbohydrate) and **packages** it into **secretory vesicles**.
5. The vesicles move along **microtubules** to the **cell surface membrane**, fuse with it and release amylase by **exocytosis**.
6. **Mitochondria** supply the **ATP** needed for protein synthesis, vesicle movement and exocytosis.`,
    },
  ],
  games: [
    { name: "Zoom Limit", idea: "A slider zooms into a cell photo; past each microscope's resolution limit the image blurs instead of showing more detail.", how: "Players pick which microscope (light, SEM, TEM) they need to see a named structure (nucleolus, ribosome, cristae, cell surface texture) and predict its size in nm; points for the cheapest microscope that still resolves it.", teaches: "1.1" },
    { name: "Secretion Relay", idea: "Students drag protein 'parcels' that must pass through organelle stations in the correct order to leave the cell.", how: "Each station asks one action (transcribe, translate, fold, modify, package, exocytosis); wrong order sends the parcel back to the nucleus; a timer rewards fluent sequences, and a mitochondrion 'ATP meter' must be kept topped up.", teaches: "1.2" },
  ],
};

AS.chapters["2"] = {
  gaps: "The notes list the polysaccharides but not why each structure suits its job, and skip how to run a colorimeter-based semi-quantitative test properly.",
  quick: `**Must-know definitions**
- **Condensation**: two molecules join with the removal of a molecule of water. **Hydrolysis**: a bond is broken by adding water.
- **Reducing sugar**: can donate electrons, reducing Cu²⁺ in Benedict's to Cu⁺ (brick-red copper(I) oxide). All monosaccharides and maltose; **not** sucrose.
- **Ribose** is a pentose (5-carbon) sugar found in RNA and ATP.
- **Prosthetic group**: a non-protein group permanently attached to a protein (haem in haemoglobin).

**Common mistakes**
- Saying cellulose is made of α-glucose. It is **β-glucose**, with every other monomer rotated 180°.
- Saying glycogen is "soluble so it can move". Stores are **insoluble**, so they do not lower the water potential of the cell.
- Forgetting that in the non-reducing sugar test you must **neutralise** with sodium hydrogencarbonate before adding Benedict's.

**Exam technique**
- Structure -> function every time: "branched, **so** many ends for enzymes to hydrolyse at once, **so** glucose is released quickly".
- Semi-quantitative method: same **volume** of sample and of Benedict's (in excess), same **temperature** and **time** in the water bath, a set of **known concentrations** for comparison, and repeats.
- Colorimeter: zero with a blank, use the same filter, plot a **calibration curve** and read the unknown from it.`,
  questions: [
    {
      id: "as-biology-2-1", part: "2.2", paper: "P2", cmd: "State", marks: 2,
      stem: null,
      q: "State two ways in which the structure of cellulose differs from the structure of amylose.",
      scheme: [
        "1 mark each, max 2:",
        "cellulose made of beta-glucose, amylose of alpha-glucose",
        "in cellulose alternate glucose molecules are rotated / inverted 180°",
        "cellulose chains are straight, amylose is coiled into a helix",
        "cellulose chains are linked to each other by hydrogen bonds to form microfibrils, amylose is not",
      ],
      model: `1. Cellulose is made of **β-glucose**, whereas amylose is made of **α-glucose**.
2. Cellulose forms **straight chains** (every other glucose is rotated 180°) that **hydrogen bond** to neighbouring chains to make **microfibrils**, whereas amylose coils into a **helix**.`,
    },
    {
      id: "as-biology-2-2", part: "2.2", paper: "P2", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain how the structure of glycogen makes it suitable as an energy store in liver cells.",
      scheme: [
        "1 mark: highly branched (many 1,6 glycosidic bonds) so many ends / enzymes can hydrolyse at many points at once, so glucose released rapidly",
        "1 mark: compact / coiled, so a lot of glucose stored in a small space",
        "1 mark: insoluble, so does not affect the water potential of the cell / no osmotic effect",
        "1 mark: large molecule, so cannot diffuse out of the cell",
        "Max 3",
      ],
      model: `- Glycogen is **highly branched** (many 1,6 glycosidic bonds), so it has **many ends**. Enzymes can **hydrolyse** many ends at once, so **glucose is released rapidly** when needed.
- It is **compact**, so a lot of glucose is stored in a small volume of the cell.
- It is **insoluble**, so it does **not lower the water potential** of the liver cell, so water does not enter by osmosis.`,
    },
    {
      id: "as-biology-2-3", part: "2.1", paper: "P2", cmd: "Describe", marks: 5,
      stem: "Ravi wants to estimate the concentration of reducing sugar in a sample of lychee juice from a market stall in Flacq. He has Benedict's solution, glucose powder, distilled water, a water bath and a colorimeter.",
      q: "Describe how Ravi could use these to estimate the concentration of reducing sugar in the juice.",
      scheme: [
        "1 mark: make a range of known glucose concentrations (by serial or proportional dilution), at least 5",
        "1 mark: add the same volume of each solution (and the juice) to the same volume of Benedict's solution, in excess",
        "1 mark: heat in a water bath at the same temperature (e.g. 80-100 °C) for the same time",
        "1 mark: use the colorimeter (same filter, zeroed with a blank) to measure absorbance / transmission of each, after removing the precipitate",
        "1 mark: plot a calibration curve of colorimeter reading against glucose concentration",
        "1 mark: read the concentration of the juice from the curve; dilute juice if it is outside the range",
        "1 mark: repeat and calculate a mean",
        "Max 5",
      ],
      model: `Plan: known standards -> same conditions -> measure -> calibration curve.
1. Make a **range of known glucose concentrations** (for example 0, 0.2, 0.4, 0.6, 0.8, 1.0%) by diluting a stock solution with distilled water.
2. Put the **same volume** (e.g. 2 cm³) of each standard and of the juice into separate tubes and add the **same volume of Benedict's solution in excess**.
3. Heat all tubes in the **same water bath** (e.g. 90 °C) for the **same time** (e.g. 5 minutes).
4. Remove the precipitate (filter or centrifuge), zero the **colorimeter** with a blank and measure the **absorbance** of each solution with the **same filter**. More sugar means less blue Cu²⁺ left in solution.
5. Plot a **calibration curve** of absorbance against glucose concentration and **read off** the juice's concentration.
6. **Repeat** each and use the **mean**; dilute the juice if it lies outside the standards.`,
    },
    {
      id: "as-biology-2-4", part: "2.4", paper: "P2", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain how the high specific heat capacity of water is important to organisms living in the sea around Mauritius.",
      scheme: [
        "1 mark: hydrogen bonds between water molecules must be broken / absorb a lot of energy before the molecules move faster",
        "1 mark: so a large input of energy causes only a small rise in temperature (temperature changes slowly)",
        "1 mark: sea temperature stays (relatively) stable / stable habitat",
        "1 mark: enzymes in marine organisms work close to their optimum / body temperature of marine organisms stays stable",
        "Max 3",
      ],
      model: `- Water molecules are held together by **hydrogen bonds**, so a lot of **energy** is needed to make the molecules move faster.
- This means a large energy input (for example strong sun in summer) causes only a **small rise in temperature**.
- So the sea is a **thermally stable habitat**, and the **enzymes** of marine organisms can keep working close to their **optimum temperature**.`,
    },
    {
      id: "as-biology-2-5", part: "2.3", paper: "P2", cmd: "Explain", marks: 6,
      stem: null,
      q: "Describe the structure of a haemoglobin molecule and explain how its structure is related to its function.",
      scheme: [
        "1 mark: globular protein with quaternary structure / four polypeptide chains",
        "1 mark: two alpha and two beta chains",
        "1 mark: each chain has a haem (prosthetic) group containing Fe²⁺",
        "1 mark: each haem / Fe²⁺ binds one O₂ molecule, so one haemoglobin carries up to 4 O₂",
        "1 mark: hydrophilic R groups on the outside, so soluble (in the cytoplasm of red blood cells)",
        "1 mark: hydrophobic R groups inside help hold the specific (tertiary) shape",
        "1 mark: when one O₂ binds the shape changes, making it easier for the next O₂ to bind (cooperative binding)",
        "Max 6, at least 2 marks must be for function links",
      ],
      model: `Structure:
- Haemoglobin is a **globular protein** with **quaternary structure**: four polypeptide chains, **two α and two β**.
- Each chain has a **haem group** (a **prosthetic group**) containing an **Fe²⁺** ion.

Structure -> function:
- Each Fe²⁺ binds **one O₂**, so one haemoglobin molecule can carry **four O₂**.
- **Hydrophilic R groups** face outwards, so haemoglobin is **soluble** in the cytoplasm of red blood cells; **hydrophobic R groups** point inwards and help keep the precise 3D shape.
- When the first O₂ binds, the molecule **changes shape**, so the next O₂ molecules bind more easily. This lets haemoglobin load O₂ quickly in the lungs.`,
    },
  ],
  games: [
    { name: "Benedict's Colour Lab", idea: "A virtual water bath where students add sugar samples and watch a colour change, then must estimate concentration.", how: "Each round gives a mystery drink (fruit juice, soft drink, milk); players choose volumes, temperature and time; inconsistent conditions give misleading colours; they build a calibration curve to score.", teaches: "2.1" },
    { name: "Polymer Builder", idea: "Students snap α- and β-glucose tiles together with 1,4 or 1,6 bonds to build amylose, amylopectin, glycogen or cellulose to order.", how: "A customer card asks for a molecule with a job (fast release store, strong wall); students build it, and the game tests it (enzyme ends, tensile pull, solubility) to show whether the structure fits.", teaches: "2.2" },
  ],
};

AS.chapters["3"] = {
  gaps: "The notes miss exam definitions of activation energy and denaturation, drawing a tangent for initial rate, and how to set up a fair free vs immobilised enzyme comparison.",
  quick: `**Must-know definitions**
- **Activation energy**: the minimum energy needed to start a reaction. Enzymes **lower** it.
- **Denaturation**: a permanent change to the **tertiary structure** (hydrogen and ionic bonds broken) so the **active site** is no longer complementary to the substrate.
- **Km**: the substrate concentration at which the rate is half of **Vmax**. Lower Km = higher affinity.
- **Initial rate**: the gradient of the tangent to the curve at time zero.

**Common mistakes**
- Saying high temperature "kills" an enzyme. Enzymes are not alive: they are **denatured**.
- Saying the substrate is "the same shape" as the active site. It is **complementary**.
- Saying low temperature denatures enzymes. It only lowers kinetic energy, so fewer **successful collisions**.

**Exam technique**
- Describe a graph with numbers and units ("rate rose from 12 to 41 au between 20 and 50 °C"), then explain.
- At high substrate, the limiting factor is **enzyme concentration** (all active sites occupied).
- Practical marks: name the independent, dependent and control variables, say **how** to control each (water bath, buffer, same volumes), and add repeats and a control (boiled enzyme or beads without enzyme).`,
  questions: [
    {
      id: "as-biology-3-1", part: "3.1", paper: "P2", cmd: "Explain", marks: 2,
      stem: null,
      q: "Explain why an enzyme can only catalyse one type of reaction.",
      scheme: [
        "1 mark: the active site has a specific shape (due to the tertiary structure)",
        "1 mark: only one substrate is complementary to the active site / can bind to form an enzyme-substrate complex",
      ],
      model: `The **active site** has a **specific shape**, set by the enzyme's **tertiary structure**. Only a substrate with a **complementary** shape can bind to it and form an **enzyme-substrate complex**, so only one reaction is catalysed.`,
    },
    {
      id: "as-biology-3-2", part: "3.2", paper: "P2", cmd: "Describe and explain", marks: 4,
      stem: "A student measured the rate of activity of a protease at different temperatures. Results (arbitrary units): 20 °C, 12; 30 °C, 22; 40 °C, 35; 50 °C, 41; 60 °C, 18; 70 °C, 2.",
      q: "Describe and explain the effect of temperature on the rate of activity between 50 °C and 70 °C.",
      scheme: [
        "1 mark: rate decreases from 41 au at 50 °C to 2 au at 70 °C (figures with units)",
        "1 mark: hydrogen / ionic bonds in the enzyme break (increased vibration)",
        "1 mark: tertiary structure changes / active site changes shape",
        "1 mark: substrate no longer complementary / fewer enzyme-substrate complexes form",
        "1 mark: enzyme denatured",
        "Max 4",
      ],
      model: `**Describe**: the rate falls sharply, from **41 au at 50 °C** to **2 au at 70 °C**.
**Explain**: above the optimum, the enzyme molecules vibrate so much that **hydrogen and ionic bonds** in the protein break. The **tertiary structure** changes, so the **active site changes shape** and is no longer **complementary** to the substrate. Fewer **enzyme-substrate complexes** form; by 70 °C almost all the enzyme is **denatured**.`,
    },
    {
      id: "as-biology-3-3", part: "3.2", paper: "P2", cmd: "Explain", marks: 4,
      stem: "The activity of an enzyme was measured at different substrate concentrations, with and without substance X. Without X: Vmax = 50 µmol min⁻¹, Km = 2 mmol dm⁻³. With X: Vmax = 50 µmol min⁻¹, Km = 6 mmol dm⁻³.",
      q: "(a) State the type of inhibitor that X is. [1]\n(b) Explain how the data support your answer. [3]",
      scheme: [
        "(a) 1 mark: competitive (inhibitor)",
        "(b) 1 mark: Vmax unchanged (50 µmol min⁻¹ in both)",
        "(b) 1 mark: Km increased from 2 to 6 mmol dm⁻³, so more substrate needed to reach half Vmax / lower apparent affinity",
        "(b) 1 mark: X has a similar shape to the substrate and binds to the active site",
        "(b) 1 mark: at high substrate concentration the substrate outcompetes X / more substrate-active site collisions, so Vmax still reached",
        "(b) Max 3",
      ],
      model: `(a) **Competitive** inhibitor.

(b)
- **Vmax is unchanged** (50 µmol min⁻¹ with and without X), so at high substrate concentration the inhibition is **overcome**: substrate molecules **outcompete** X for the active sites.
- **Km rises from 2 to 6 mmol dm⁻³**, so more substrate is needed to reach half Vmax.
- This fits X having a **similar shape to the substrate** and binding to the **active site**, blocking it temporarily.`,
    },
    {
      id: "as-biology-3-4", part: "3.2", paper: "P2", cmd: "Describe", marks: 6,
      stem: "A dairy in Mauritius wants lactose-free milk. A student compares free lactase with lactase immobilised in alginate beads. Lactase hydrolyses lactose to glucose and galactose. Glucose test strips are available.",
      q: "Describe how the student could compare the activity of free lactase and immobilised lactase.",
      scheme: [
        "1 mark: independent variable: free vs immobilised enzyme; dependent: glucose concentration (test strip) / time for glucose to appear",
        "1 mark: same mass / volume and concentration of lactase in both (same enzyme solution mixed into the alginate as used free)",
        "1 mark: same volume and concentration of milk / lactose solution",
        "1 mark: same temperature using a water bath",
        "1 mark: same pH using a buffer",
        "1 mark: test samples at regular time intervals / same time with glucose strips (or pass milk through a column of beads at the same flow rate)",
        "1 mark: control: alginate beads with no enzyme, to show alginate does not produce glucose",
        "1 mark: repeat at least 3 times and calculate means",
        "Max 6",
      ],
      model: `**Variables**
- Independent: **free vs immobilised** lactase. Dependent: **glucose concentration** shown by the test strip after set times.
- Controlled, and how: **same volume and concentration of lactase** (mix the same enzyme solution into the alginate as is used free), **same volume of milk**, **same temperature** (water bath, e.g. 30 °C), **same pH** (buffer).

**Method**
1. Add the free lactase to one beaker of milk and the beads to another, at the same time.
2. Test a drop from each with a **glucose test strip every minute** for 10 minutes and record the concentration.
3. **Control**: beads made **without lactase**, to show the alginate itself makes no glucose.
4. **Repeat** three times and calculate **means**; compare how quickly glucose appears in each.`,
    },
  ],
  games: [
    { name: "Active Site Locksmith", idea: "Substrates and inhibitor shapes float past an enzyme; students rotate and dock only those that are complementary.", how: "As the temperature slider rises, the active site outline warps (denaturation) and docking fails; competitive inhibitors can be flushed out by adding more substrate, non-competitive ones cannot.", teaches: "3.1, 3.2" },
    { name: "Km Hunter", idea: "Students run virtual assays at chosen substrate concentrations to find Vmax and Km of a mystery enzyme with the fewest tests.", how: "Each test costs 'lab credits'; they plot points, draw the curve and estimate Km at half Vmax; a hidden inhibitor round asks them to identify its type from the shifted curve.", teaches: "3.2" },
  ],
};

AS.chapters["4"] = {
  gaps: "The notes skip the beetroot membrane-permeability practical, how to read the no-change point from a mass-change graph, and why % change in mass is used.",
  quick: `**Must-know definitions**
- **Partially permeable**: lets some molecules through (water, small non-polar molecules) but not others.
- **Osmosis**: net movement of water molecules from a region of **higher water potential** to **lower water potential** through a **partially permeable membrane**.
- **Facilitated diffusion**: passive movement down a concentration gradient through **channel** or **carrier** proteins.
- **Active transport**: movement **against** a concentration gradient using **carrier proteins** and **ATP** from respiration.

**Common mistakes**
- Writing "water moves from high to low concentration". Use **water potential**.
- Saying plant cells "burst". The **cell wall** stops them; they become **turgid**.
- Forgetting that plotting **% change** in mass allows for pieces having different starting masses.
- Saying channel proteins change shape. That is **carrier** proteins.

**Exam technique**
- Water potential graphs: the point where the line crosses **0% change** is where the tissue's water potential equals the solution's (no net movement).
- Beetroot practical: higher temperature makes phospholipids **more fluid** and **denatures membrane proteins**, so more red pigment (betalain) leaks out. Measure with a colorimeter.
- SA:V: calculate both surface area and volume with units, then give the ratio as **x : 1**.`,
  questions: [
    {
      id: "as-biology-4-1", part: "4.2", paper: "P2", cmd: "Explain", marks: 2,
      stem: null,
      q: "Explain why oxygen can cross a cell surface membrane by simple diffusion but glucose cannot.",
      scheme: [
        "1 mark: oxygen is small and non-polar so it can pass through the hydrophobic (fatty acid tail) core of the bilayer",
        "1 mark: glucose is (larger and) polar / water-soluble so it cannot pass through the hydrophobic core and needs a (carrier / channel) protein",
      ],
      model: `- **Oxygen** is **small and non-polar**, so it dissolves in and passes straight through the **hydrophobic core** of the phospholipid bilayer.
- **Glucose** is larger and **polar**, so it is repelled by the hydrophobic fatty acid tails; it needs **carrier proteins** (facilitated diffusion or active transport).`,
    },
    {
      id: "as-biology-4-2", part: "4.2", paper: "P2", cmd: "Explain", marks: 4,
      stem: "Potato cylinders were left in sucrose solutions for 24 hours. Percentage change in mass: 0.0 mol dm⁻³, +18%; 0.2 mol dm⁻³, +8%; 0.4 mol dm⁻³, -3%; 0.6 mol dm⁻³, -12%; 0.8 mol dm⁻³, -20%.",
      q: "(a) Estimate the sucrose concentration with the same water potential as the potato tissue. [1]\n(b) Explain the result for 0.8 mol dm⁻³. [2]\n(c) Explain why the results are given as percentage change in mass. [1]",
      scheme: [
        "(a) 1 mark: 0.33 to 0.37 mol dm⁻³ (where the line crosses 0%)",
        "(b) 1 mark: the solution has a lower (more negative) water potential than the potato cells",
        "(b) 1 mark: water leaves the cells by osmosis (through the partially permeable membrane), so the mass falls (by 20%)",
        "(c) 1 mark: cylinders had different starting masses, so % change allows a fair comparison",
      ],
      model: `(a) The change crosses 0% between 0.2 (+8%) and 0.4 (-3%) mol dm⁻³, at about **0.35 mol dm⁻³**.

(b) The 0.8 mol dm⁻³ solution has a **lower water potential** than the potato cells, so water moves **out of the cells by osmosis** through the partially permeable membranes, and the mass **falls by 20%**.

(c) The cylinders did not all start with the same mass, so **percentage change** lets the results be **compared fairly**.`,
    },
    {
      id: "as-biology-4-3", part: "4.1", paper: "P2", cmd: "Describe", marks: 3,
      stem: null,
      q: "Glucagon is a hormone that does not enter its target cells. Describe how glucagon causes a response inside a liver cell.",
      scheme: [
        "1 mark: glucagon (ligand) binds to a specific / complementary receptor on the cell surface membrane",
        "1 mark: the receptor (glycoprotein) changes shape",
        "1 mark: this activates a G protein / enzyme inside the cell, producing a second messenger (cAMP)",
        "1 mark: second messenger activates a cascade of enzymes, amplifying the signal (leading to glycogen breakdown)",
        "Max 3",
      ],
      model: `1. Glucagon (the **ligand**) binds to a **specific receptor** on the **cell surface membrane**, which is **complementary** to it.
2. The receptor **changes shape** and activates a protein inside the membrane (a **G protein**), which activates an enzyme that makes a **second messenger**, **cAMP**.
3. cAMP starts an **enzyme cascade**, so the signal is **amplified** and many glycogen molecules are broken down.`,
    },
    {
      id: "as-biology-4-4", part: "4.1", paper: "P2", cmd: "Describe", marks: 6,
      stem: "Beetroot cells contain a red pigment inside the vacuole. The pigment leaks out when membranes are damaged.",
      q: "Describe how you could investigate the effect of temperature on the permeability of beetroot cell membranes.",
      scheme: [
        "1 mark: cut pieces of the same size (cork borer and ruler / same surface area)",
        "1 mark: wash / rinse pieces to remove pigment from cut cells",
        "1 mark: same volume of distilled water in each tube",
        "1 mark: range of at least 5 temperatures (e.g. 20 to 70 °C) using water baths, checked with a thermometer",
        "1 mark: leave for the same time (e.g. 20 minutes)",
        "1 mark: measure colour of the water with a colorimeter (absorbance) / compare against colour standards",
        "1 mark: repeat each temperature (3 times) and calculate means",
        "1 mark: expected result: more pigment / higher absorbance at higher temperature because membranes more fluid / proteins denatured",
        "Max 6",
      ],
      model: `**Variables**: independent = temperature; dependent = **absorbance** of the surrounding water (amount of pigment leaked); controlled = size of beetroot pieces, volume of water, time.

**Method**
1. Cut beetroot cylinders with a **cork borer** and trim them to the **same length**.
2. **Rinse** them in water to remove pigment released from cells damaged by cutting.
3. Put each piece in the **same volume** of distilled water in **water baths** at 20, 30, 40, 50, 60 and 70 °C, for the **same time** (20 minutes).
4. Remove the pieces, shake the tubes, and measure the **absorbance** of the water with a **colorimeter** (zeroed with distilled water, blue-green filter).
5. **Repeat** three times at each temperature and calculate **means**.

**Expected**: absorbance rises with temperature, steeply above about 50 °C, because phospholipids become **more fluid** and **membrane proteins denature**, so pigment leaks out.`,
    },
  ],
  games: [
    { name: "Osmosis Bank", idea: "Cells are bank accounts of water; solutions are shops with different water potential prices.", how: "Players move red blood cells and plant cells between solutions and predict lysis, crenation, turgor or plasmolysis before the animation runs; reading water potentials correctly (negative numbers) earns coins.", teaches: "4.2" },
    { name: "Membrane Bouncer", idea: "Students run the door of a phospholipid bilayer club, deciding how each molecule gets in.", how: "Molecules arrive (O₂, glucose, Na⁺, water, a protein); players assign simple diffusion, channel, carrier, active pump or endocytosis, and must spend ATP for the right ones; wrong calls let 'gate crashers' wreck the cell.", teaches: "4.1, 4.2" },
  ],
};

AS.chapters["5"] = {
  gaps: "The notes miss how DNA mass changes on a cell-cycle graph, why telomeres shorten, and how to estimate the time spent in each stage from cell counts.",
  quick: `**Must-know definitions**
- **Chromatid**: one of two identical copies of DNA in a replicated chromosome, joined at the **centromere**.
- **Telomere**: repeated, non-coding DNA at the end of a chromosome. DNA polymerase cannot copy the very end of a strand, so a little is lost each replication; telomeres are lost instead of genes.
- **Stem cell**: an unspecialised cell that can divide by mitosis and differentiate into specialised cells.
- **Mitotic index** = number of cells in mitosis ÷ total number of cells.

**Common mistakes**
- Saying DNA replicates during prophase. It replicates in the **S phase of interphase**.
- Mixing up chromosome number and DNA mass: after S phase the **DNA mass doubles** but the **chromosome number is unchanged**.
- Writing "chromosomes separate" in anaphase. **Sister chromatids** separate after the **centromeres divide**.

**Exam technique**
- DNA mass graphs: rise = S phase; fall by half = cytokinesis (two cells).
- Time in a stage = (cells in that stage ÷ total cells) x length of the cell cycle. State the assumption: the proportion of cells in a stage is proportional to the time spent in it.
- Stage identification from photos: give the **visible evidence** (e.g. "chromatids at opposite poles, V-shapes").`,
  questions: [
    {
      id: "as-biology-5-1", part: "5.1", paper: "P2", cmd: "State", marks: 2,
      stem: null,
      q: "State two roles of mitosis in a multicellular organism.",
      scheme: [
        "1 mark each, max 2: growth; repair of tissues; replacement of cells; asexual reproduction; clonal expansion of lymphocytes in an immune response",
      ],
      model: `1. **Growth** (producing more genetically identical cells).
2. **Repair** of damaged tissues and **replacement** of worn-out cells (e.g. skin, red blood cell production).`,
    },
    {
      id: "as-biology-5-2", part: "5.1", paper: "P2", cmd: "Explain", marks: 3,
      stem: "The mass of DNA in a cell was measured during one cell cycle. 0 to 8 hours: 6 pg. 8 to 14 hours: rises steadily to 12 pg. 14 to 20 hours: 12 pg. At 21 hours: falls to 6 pg.",
      q: "Explain the changes in the mass of DNA between 8 and 14 hours and at 21 hours.",
      scheme: [
        "1 mark: 8 to 14 hours is the S phase (of interphase)",
        "1 mark: DNA is replicated, so the mass doubles from 6 to 12 pg / each chromosome now has two sister chromatids",
        "1 mark: at 21 hours sister chromatids have separated into two nuclei (mitosis) and the cell divides by cytokinesis, so each cell has half the DNA, 6 pg",
      ],
      model: `- **8 to 14 hours**: this is the **S phase**. DNA is **replicated**, so the mass doubles from **6 pg to 12 pg**; each chromosome is now two **sister chromatids**.
- **21 hours**: the sister chromatids have been separated into **two nuclei** by mitosis and the cell has divided by **cytokinesis**, so each daughter cell has **6 pg**, the original mass.`,
    },
    {
      id: "as-biology-5-3", part: "5.2", paper: "P2", cmd: "Calculate", marks: 4,
      stem: "A root tip squash of garlic was stained and 200 cells were counted: interphase 170, prophase 14, metaphase 6, anaphase 4, telophase 6. One cell cycle takes 20 hours.",
      q: "(a) Calculate the mitotic index. [1]\n(b) Estimate the time spent in metaphase, in minutes. Show your working. [2]\n(c) Explain why a root tip is used. [1]",
      scheme: [
        "(a) 1 mark: 30 / 200 = 0.15",
        "(b) 1 mark: 6 / 200 x 20 hours = 0.6 hours",
        "(b) 1 mark: 36 minutes",
        "(c) 1 mark: meristem / region of active cell division, so many cells are in mitosis",
      ],
      model: `(a) Cells in mitosis = 14 + 6 + 4 + 6 = 30. Mitotic index = 30 / 200 = **0.15**.

(b) Time in metaphase = (6 / 200) x 20 h = 0.6 h = 0.6 x 60 = **36 minutes**. (Assumes the fraction of cells in a stage is proportional to the time spent in that stage.)

(c) The root tip contains a **meristem**, where cells are **actively dividing**, so many cells are seen in mitosis.`,
    },
    {
      id: "as-biology-5-4", part: "5.1", paper: "P2", cmd: "Explain", marks: 2,
      stem: null,
      q: "Explain the importance of telomeres.",
      scheme: [
        "1 mark: DNA polymerase cannot replicate the very end of a DNA strand, so the end shortens each time DNA is replicated",
        "1 mark: telomeres are (repeated) non-coding sequences, so they are shortened instead of genes, preventing loss of genetic information",
      ],
      model: `Each time DNA is replicated, **DNA polymerase cannot copy the very end** of the strand, so the chromosome gets a little shorter. **Telomeres** are **repeated non-coding sequences** at the ends, so they are lost instead of **genes**, and no genetic information is lost (until the telomeres run out).`,
    },
    {
      id: "as-biology-5-5", part: "5.2", paper: "P2", cmd: "Describe", marks: 6,
      stem: null,
      q: "Describe the behaviour of chromosomes during mitosis in an animal cell, from prophase to telophase, and explain how this produces genetically identical daughter cells.",
      scheme: [
        "1 mark: prophase: chromosomes condense / shorten and thicken, visible as two sister chromatids joined at a centromere",
        "1 mark: prophase: centrioles move to opposite poles and the spindle forms; nuclear envelope breaks down",
        "1 mark: metaphase: chromosomes line up on the equator, centromeres attached to spindle fibres",
        "1 mark: anaphase: centromeres divide, sister chromatids pulled to opposite poles by spindle fibres shortening",
        "1 mark: telophase: chromatids (now chromosomes) reach the poles, uncoil, nuclear envelope reforms",
        "1 mark: sister chromatids are identical copies (from semi-conservative replication), and one of each goes to each pole, so each nucleus has the same chromosomes / same number as the parent",
        "Max 6; the identical-cells explanation point is needed for full marks",
      ],
      model: `- **Prophase**: chromosomes **condense** and become visible as two **sister chromatids** joined at a **centromere**; the spindle forms and the nuclear envelope breaks down.
- **Metaphase**: chromosomes line up on the **equator**, each centromere attached to **spindle fibres**.
- **Anaphase**: **centromeres divide** and the spindle fibres shorten, pulling **sister chromatids to opposite poles**.
- **Telophase**: chromatids reach the poles, **uncoil**, and a **nuclear envelope** reforms around each set.

Why identical: sister chromatids are **identical copies** made by DNA replication, and **one chromatid of every chromosome** goes to each pole, so both nuclei have the **same number and type of chromosomes** as the parent cell.`,
    },
  ],
  games: [
    { name: "Cell Cycle DJ", idea: "A circular 'turntable' of the cell cycle where students set the DNA mass meter and chromosome counter as the needle passes each phase.", how: "The needle spins through G1, S, G2, mitosis and cytokinesis; players must adjust two dials (DNA mass, chromosome number) at the right moment; mistakes make the track skip.", teaches: "5.1" },
    { name: "Squash Count", idea: "A zoomable root tip photomicrograph where students tag each cell's stage and the game calculates mitotic index and stage times.", how: "Players click cells to label them; the game checks against hidden answers and then asks them to compute stage durations for a given cycle length, rewarding correct reasoning about the proportion assumption.", teaches: "5.2" },
  ],
};

AS.chapters["6"] = {
  gaps: "The notes miss converting DNA triplets to codons and anticodons, how tRNA is loaded with its amino acid, and reading density-band data for semi-conservative replication.",
  quick: `**Must-know definitions**
- **Template strand**: the DNA strand that is read to make mRNA (mRNA is complementary to it). The other strand is the **coding** strand.
- **Codon**: three bases on mRNA. **Anticodon**: the three complementary bases on tRNA.
- **Semi-conservative replication**: each new DNA molecule has one original strand and one new strand.
- **Gene mutation**: a change in the base sequence of DNA.

**Common mistakes**
- Using T in mRNA. RNA has **uracil** instead of thymine.
- Saying DNA polymerase breaks hydrogen bonds. That is **DNA helicase**.
- Saying mRNA is translated in the nucleus. Translation happens at **ribosomes in the cytoplasm**.
- Forgetting that each tRNA is loaded with a **specific amino acid** using energy from **ATP** before translation.

**Exam technique**
- Base-pairing chain: DNA template TAC -> mRNA AUG -> tRNA anticodon UAC.
- Density gradient data (heavy ¹⁵N / light ¹⁴N): after one generation in ¹⁴N all DNA is **hybrid**; after two, **half hybrid, half light**. Conservative replication would give heavy + light bands after one generation.
- Mutation questions: substitution can be **silent** (degenerate code); insertion or deletion causes a **frameshift**.`,
  questions: [
    {
      id: "as-biology-6-1", part: "6.2", paper: "P2", cmd: "State", marks: 2,
      stem: "Part of the template strand of a gene has the base sequence: TAC GGA.",
      q: "State (a) the mRNA sequence transcribed from it and (b) the anticodons of the two tRNA molecules that bind to this mRNA.",
      scheme: [
        "(a) 1 mark: AUG CCU",
        "(b) 1 mark: UAC GGA",
      ],
      model: `(a) mRNA is complementary to the template, with U instead of T: **AUG CCU**.
(b) Anticodons are complementary to the codons: **UAC** and **GGA**.`,
    },
    {
      id: "as-biology-6-2", part: "6.1", paper: "P2", cmd: "State", marks: 3,
      stem: null,
      q: "State three differences between the structure of a DNA molecule and the structure of an mRNA molecule.",
      scheme: [
        "1 mark each, max 3:",
        "DNA has deoxyribose, mRNA has ribose",
        "DNA has thymine, mRNA has uracil",
        "DNA is double-stranded, mRNA single-stranded",
        "DNA is a (double) helix, mRNA is not",
        "DNA is much longer / more nucleotides",
        "DNA has hydrogen bonds between base pairs (along whole length), mRNA has none",
      ],
      model: `1. DNA contains the sugar **deoxyribose**, whereas mRNA contains **ribose**.
2. DNA contains the base **thymine**, whereas mRNA contains **uracil**.
3. DNA is **double-stranded** (a double helix held by hydrogen bonds), whereas mRNA is **single-stranded** and much shorter.`,
    },
    {
      id: "as-biology-6-3", part: "6.1", paper: "P2", cmd: "Explain", marks: 4,
      stem: "Bacteria were grown for many generations in a medium with heavy nitrogen (¹⁵N), then moved to a medium with light nitrogen (¹⁴N). DNA was extracted and spun in a density gradient. Generation 0: one heavy band. Generation 1: one band of intermediate density. Generation 2: two bands, half intermediate and half light.",
      q: "Explain how these results support semi-conservative replication and not conservative replication.",
      scheme: [
        "1 mark: generation 1: each DNA molecule has one ¹⁵N (old) strand and one ¹⁴N (new) strand, so it is intermediate / hybrid",
        "1 mark: conservative replication would give one heavy and one light band in generation 1",
        "1 mark: generation 2: each hybrid strand acts as a template; ¹⁵N strands pair with new ¹⁴N strands (hybrid) and ¹⁴N strands with ¹⁴N (light)",
        "1 mark: so half intermediate and half light, as observed",
        "1 mark: conservative replication would give heavy and light bands (1 heavy : 3 light) in generation 2, with no intermediate",
        "Max 4",
      ],
      model: `- **Generation 1**: there is **one intermediate band**. In semi-conservative replication each new molecule has **one old ¹⁵N strand and one new ¹⁴N strand**, so all DNA is hybrid. Conservative replication would give **one heavy and one light band**, which was not seen.
- **Generation 2**: each strand of the hybrid DNA acts as a **template**. The ¹⁵N strands pair with new ¹⁴N strands (**intermediate**) and the ¹⁴N strands pair with ¹⁴N (**light**), giving **half intermediate, half light**. Conservative replication would give heavy and light bands with **no intermediate band**.`,
    },
    {
      id: "as-biology-6-4", part: "6.2", paper: "P2", cmd: "Describe", marks: 6,
      stem: null,
      q: "Describe how a gene is used to make a polypeptide.",
      scheme: [
        "1 mark: DNA helicase / hydrogen bonds broken, the DNA of the gene unwinds and separates",
        "1 mark: RNA polymerase joins free RNA nucleotides complementary to the template strand (A-U, C-G)",
        "1 mark: pre-mRNA formed; introns removed and exons joined (splicing)",
        "1 mark: mRNA leaves the nucleus through a nuclear pore and attaches to a ribosome",
        "1 mark: tRNA molecules carrying specific amino acids bind by complementary anticodon to codon",
        "1 mark: peptide bond forms between adjacent amino acids (at the ribosome)",
        "1 mark: ribosome moves along the mRNA one codon at a time; starts at start codon (AUG), ends at a stop codon",
        "Max 6",
      ],
      model: `**Transcription (nucleus)**
1. The gene **unwinds** and the hydrogen bonds between bases break, exposing the **template strand**.
2. **RNA polymerase** joins free **RNA nucleotides** that are **complementary** to the template (A with U, C with G), making **pre-mRNA**.
3. **Introns** are removed and **exons** are joined (splicing) to give **mRNA**, which leaves through a **nuclear pore**.

**Translation (ribosome)**
4. The mRNA attaches to a **ribosome**. **tRNA** molecules, each carrying a specific amino acid, bind with their **anticodons** complementary to the **codons**, starting at **AUG**.
5. A **peptide bond** forms between adjacent amino acids, and the ribosome moves along **one codon at a time**.
6. This continues until a **stop codon** is reached and the polypeptide is released.`,
    },
    {
      id: "as-biology-6-5", part: "6.2", paper: "P2", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain why the deletion of one base in a gene usually has a greater effect on the polypeptide than the substitution of one base.",
      scheme: [
        "1 mark: deletion causes a frameshift: every codon after the deletion is changed",
        "1 mark: so many amino acids change (different primary structure), and the tertiary structure / function is likely lost (or a stop codon appears early)",
        "1 mark: substitution changes only one codon, so at most one amino acid changes",
        "1 mark: substitution may have no effect because the code is degenerate (new codon codes for the same amino acid)",
        "Max 3",
      ],
      model: `- A **deletion** causes a **frameshift**: every **codon after it is read differently**, so many amino acids change (or an early stop codon appears). The **primary structure** changes a lot, so the **tertiary structure** and function are usually lost.
- A **substitution** changes only **one codon**, so at most **one amino acid** changes, and because the code is **degenerate** the new codon may code for the **same amino acid** (no effect).`,
    },
  ],
  games: [
    { name: "Codon Kitchen", idea: "mRNA 'orders' arrive at a ribosome counter and students must send the correct tRNA 'waiters' carrying amino acids.", how: "Players read codons, pick tRNA with complementary anticodons, and chain the amino acids; insertion and deletion events randomly hit the order and players must predict how the dish (protein) changes.", teaches: "6.2" },
    { name: "Heavy, Light, Hybrid", idea: "A density tube simulator where students predict band positions for three replication models over several generations.", how: "Players pick conservative, semi-conservative or dispersive, set generations in ¹⁴N, and place bands in the tube before the centrifuge spins; only one model matches the 'real' data shown afterwards.", teaches: "6.1" },
  ],
};

AS.chapters["7"] = {
  gaps: "The notes miss potometer precautions and the pi r² l calculation, a named xerophyte, and why transpiration is an unavoidable result of gas exchange.",
  quick: `**Must-know definitions**
- **Transpiration**: loss of water vapour from the leaves (mainly through stomata), after evaporation from mesophyll cell walls.
- **Cohesion**: hydrogen bonds between water molecules. **Adhesion**: attraction between water and the xylem walls.
- **Source**: where assimilates are loaded (e.g. photosynthesising leaf). **Sink**: where they are used or stored (root, fruit, growing tip).
- **Assimilates**: substances made by the plant, transported in phloem (mainly sucrose, also amino acids).

**Common mistakes**
- Saying a potometer measures transpiration. It measures **water uptake**; some water is used in photosynthesis and keeping cells turgid.
- Saying phloem only carries sugar downwards. Translocation goes **from source to sink**, which can be up or down.
- Saying the Casparian strip is in the xylem. It is in the **endodermis** walls.

**Exam technique**
- Potometer set-up: cut the shoot **under water**, assemble under water, keep it **airtight** (vaseline), dry the leaves, let it **equilibrate** before timing.
- Rate of uptake = volume ÷ time; volume of water in the capillary = **π r² x distance moved**. Watch mm vs cm.
- Xerophytes: name a plant (e.g. marram grass, *Ammophila*: rolled leaves, sunken stomata, hairs) and link each feature to **trapping humid air** and a **reduced water potential gradient**.
- Transpiration is inevitable because stomata must open for **CO₂ uptake** for photosynthesis.`,
  questions: [
    {
      id: "as-biology-7-1", part: "7.1", paper: "P2", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain how the structure of xylem vessel elements is related to their function.",
      scheme: [
        "1 mark each, max 3 (feature + function link needed):",
        "no cytoplasm / dead / empty lumen, so no obstruction to water flow",
        "no end walls, so continuous column of water / tube",
        "lignin in walls, so withstands tension / does not collapse (and waterproof)",
        "pits, so water can move sideways between vessels / around blockages",
        "narrow lumen, so adhesion to walls helps support the water column (capillarity)",
      ],
      model: `- **No end walls and no cytoplasm**, so they form a **continuous, empty tube** and water flows with little resistance.
- **Lignin** thickens the walls, so they **do not collapse** under the **tension** produced by transpiration.
- **Pits** in the walls let water **move sideways** into neighbouring vessels, so water can get around an air bubble or blockage.`,
    },
    {
      id: "as-biology-7-2", part: "7.2", paper: "P2", cmd: "Calculate", marks: 4,
      stem: "A student in Pamplemousses used a potometer with a leafy hibiscus shoot. An air bubble moved 45 mm along the capillary tube in 5 minutes. The radius of the capillary tube is 0.5 mm.",
      q: "(a) Calculate the rate of water uptake in mm³ min⁻¹. Use volume = π r² l. [3]\n(b) Explain why this rate may not equal the rate of transpiration. [1]",
      scheme: [
        "(a) 1 mark: volume = 3.14 x 0.5² x 45",
        "(a) 1 mark: = 35.3 mm³ (35.34)",
        "(a) 1 mark: rate = 35.3 / 5 = 7.1 mm³ min⁻¹ (allow 7.07)",
        "(b) 1 mark: some water taken up is used in photosynthesis / to make cells turgid / water uptake is measured, not water loss",
      ],
      model: `(a)
- Volume = π r² l = 3.14 x 0.5² x 45 = 3.14 x 0.25 x 45 = **35.3 mm³**
- Rate = 35.3 / 5 = **7.1 mm³ min⁻¹**

(b) The potometer measures **water uptake**, not loss. Some of the water taken up is **used in photosynthesis** or to keep cells **turgid**, so it is not transpired.`,
    },
    {
      id: "as-biology-7-3", part: "7.2", paper: "P2", cmd: "Explain", marks: 3,
      stem: "Marram grass grows on sand dunes. Its leaves roll up in dry conditions, have stomata in pits on the inner surface and are lined with hairs.",
      q: "Explain how these features reduce water loss.",
      scheme: [
        "1 mark: rolled leaf traps humid air inside / stomata enclosed",
        "1 mark: sunken stomata in pits trap water vapour near the stomata",
        "1 mark: hairs trap a layer of still, humid air / reduce air movement",
        "1 mark: so the water potential gradient (between leaf air spaces and outside air) is reduced, so less water vapour diffuses out",
        "Max 3",
      ],
      model: `All three features **trap a layer of humid air** next to the stomata:
- the **rolled leaf** encloses the inner surface where the stomata are;
- **stomata in pits** keep water vapour close to the pore;
- **hairs** stop air moving, so humid air is not blown away.
This **reduces the water potential gradient** between the air spaces in the leaf and the air outside, so **less water vapour diffuses out**.`,
    },
    {
      id: "as-biology-7-4", part: "7.2", paper: "P2", cmd: "Explain", marks: 2,
      stem: null,
      q: "Explain the role of the Casparian strip in the movement of water into the xylem of a root.",
      scheme: [
        "1 mark: Casparian strip (suberin) in endodermis cell walls blocks the apoplast pathway / is waterproof",
        "1 mark: water (and ions) must enter the cytoplasm / symplast, passing through the cell surface membrane, so the plant controls which ions enter the xylem",
      ],
      model: `The **Casparian strip** is a band of waterproof **suberin** in the walls of **endodermis** cells. It **blocks the apoplast pathway**, so water and ions must pass through the **cell surface membrane** into the **symplast**. This lets the plant **control which mineral ions** enter the xylem.`,
    },
    {
      id: "as-biology-7-5", part: "7.2", paper: "P2", cmd: "Explain", marks: 6,
      stem: "Sugar cane leaves make sucrose, which is stored in the stem.",
      q: "Explain how sucrose is loaded into the phloem in a leaf and moves to the stem.",
      scheme: [
        "1 mark: companion cells actively pump H⁺ out (proton pump) using ATP",
        "1 mark: H⁺ diffuse back in through co-transporter proteins, carrying sucrose with them (into companion cell)",
        "1 mark: sucrose moves into sieve tube elements through plasmodesmata",
        "1 mark: lowers the water potential in the sieve tube, so water enters by osmosis (from xylem)",
        "1 mark: increases hydrostatic pressure at the source",
        "1 mark: at the sink (stem) sucrose is removed / stored (or converted to starch), so water leaves and pressure is lower",
        "1 mark: sap moves by mass flow down the pressure gradient from source to sink, through sieve plates",
        "Max 6",
      ],
      model: `**Loading at the source (leaf)**
1. **Companion cells** use **ATP** to actively pump **H⁺** out into the cell walls.
2. H⁺ diffuse back in through **co-transporter proteins**, bringing **sucrose** with them.
3. Sucrose passes through **plasmodesmata** into the **sieve tube elements**.

**Mass flow**
4. Sucrose **lowers the water potential** in the sieve tube, so water enters by **osmosis** from the xylem, raising the **hydrostatic pressure**.
5. In the stem (the **sink**), sucrose is **unloaded and stored**, so water leaves and the pressure is **lower**.
6. Phloem sap flows by **mass flow** down this **pressure gradient**, through the sieve plates, from source to sink.`,
    },
  ],
  games: [
    { name: "Potometer Panic", idea: "A virtual potometer where tiny set-up mistakes (air leak, shoot cut in air, wet leaves) silently ruin the data.", how: "Students assemble the kit step by step, run trials in wind, heat and humidity, then calculate π r² l rates; if their numbers look wrong, they must find which step caused it.", teaches: "7.2" },
    { name: "Source to Sink Express", idea: "A railway map of a plant where sucrose 'trains' must be routed from sources to sinks that change with the season.", how: "Leaves, roots, fruits and growing tips switch between source and sink as the year passes; players keep pressure high at sources (load with ATP) and low at sinks, and must explain each reversal.", teaches: "7.1, 7.2" },
  ],
};

AS.chapters["8"] = {
  gaps: "The notes miss reading valve timings from pressure data, why elastic tissue in arteries evens out pressure, and quoting % saturation changes from a dissociation curve.",
  quick: `**Must-know definitions**
- **Partial pressure (pO₂)**: the pressure exerted by one gas in a mixture, a measure of its concentration (kPa).
- **Affinity**: how readily haemoglobin binds oxygen. Bohr shift = **lower affinity** at high pCO₂.
- **Tissue fluid**: fluid forced out of capillaries that bathes cells; plasma without the large proteins.
- **Myogenic**: the heartbeat starts in the heart muscle itself (SAN), not from nerves.

**Common mistakes**
- Saying arteries have muscle "to pump blood". Smooth muscle changes the **diameter**; **elastic fibres** stretch and **recoil** to even out pressure.
- Saying the left ventricle pumps "harder because blood goes further" with no mention of **higher pressure** needed for the systemic circulation.
- Reading % saturation off the curve without units or without stating the pO₂.

**Exam technique**
- Valves open when pressure **behind** them is higher than pressure **in front**. Compare the two numbers at each time.
- Both valves closed = ventricle volume constant (pressure rising or falling only).
- Dissociation curve answers: quote the % saturation at two pO₂ values, find the difference, then explain (oxygen unloaded to respiring tissue).
- CO₂ transport: carbonic anhydrase, H⁺ + HCO₃⁻, chloride shift, H⁺ taken up by haemoglobin (buffer, releases O₂).`,
  questions: [
    {
      id: "as-biology-8-1", part: "8.1", paper: "P2", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain how the structure of the wall of an artery is related to its function.",
      scheme: [
        "1 mark: thick wall, withstands high (blood) pressure",
        "1 mark: elastic fibres stretch when the ventricle contracts (systole) and recoil (in diastole)",
        "1 mark: so pressure is maintained / evened out / flow is smoother",
        "1 mark: smooth muscle contracts or relaxes to change the diameter of the lumen / control blood flow",
        "1 mark: smooth endothelium reduces friction",
        "Max 3",
      ],
      model: `- The wall is **thick**, so it can withstand the **high pressure** of blood leaving the ventricles.
- **Elastic fibres** stretch when blood surges in during systole and **recoil** during diastole, so the pressure is **evened out** and blood keeps flowing smoothly.
- **Smooth muscle** contracts or relaxes to change the **diameter of the lumen**, controlling blood flow to organs.`,
    },
    {
      id: "as-biology-8-2", part: "8.3", paper: "P2", cmd: "Explain", marks: 4,
      stem: "Pressures (kPa) in the left side of the heart during one cardiac cycle. Time 0.0 s: atrium 0.8, ventricle 0.6, aorta 10.5. Time 0.2 s: atrium 0.5, ventricle 8.0, aorta 9.8. Time 0.3 s: atrium 0.6, ventricle 16.0, aorta 15.5. Time 0.4 s: atrium 0.8, ventricle 6.0, aorta 12.0.",
      q: "(a) State the time at which the semilunar (aortic) valve is open. Explain your answer. [2]\n(b) Explain why the volume of blood in the left ventricle does not change at 0.2 s. [2]",
      scheme: [
        "(a) 1 mark: 0.3 s",
        "(a) 1 mark: ventricle pressure (16.0 kPa) is higher than aortic pressure (15.5 kPa), pushing the valve open",
        "(b) 1 mark: ventricle pressure (8.0) is higher than atrial pressure (0.5), so the atrioventricular / bicuspid valve is closed",
        "(b) 1 mark: ventricle pressure (8.0) is lower than aortic pressure (9.8), so the semilunar valve is closed; no blood enters or leaves",
      ],
      model: `(a) At **0.3 s**: ventricle pressure (**16.0 kPa**) is higher than aortic pressure (**15.5 kPa**), so the semilunar valve is pushed **open**.

(b) At 0.2 s the ventricle (8.0 kPa) is **above** the atrium (0.5 kPa), so the **bicuspid valve is closed**, and **below** the aorta (9.8 kPa), so the **semilunar valve is closed**. With **both valves closed**, no blood enters or leaves, so the volume stays the same while pressure builds.`,
    },
    {
      id: "as-biology-8-3", part: "8.2", paper: "P2", cmd: "Describe and explain", marks: 4,
      stem: "At a pO₂ of 4 kPa, haemoglobin is 55% saturated when pCO₂ is low, and 40% saturated when pCO₂ is high. In the lungs (pO₂ 12 kPa) it is 97% saturated in both conditions.",
      q: "Describe and explain the effect of carbon dioxide on the oxygen dissociation curve and why this is an advantage in respiring muscle.",
      scheme: [
        "1 mark: at 4 kPa, saturation lower at high pCO₂ (40%) than low pCO₂ (55%) / curve shifts to the right",
        "1 mark: CO₂ forms carbonic acid / H⁺ (via carbonic anhydrase), which binds to haemoglobin",
        "1 mark: changes the shape of haemoglobin / lowers its affinity for oxygen (Bohr effect)",
        "1 mark: respiring muscle produces CO₂, so more oxygen is unloaded where it is needed for aerobic respiration",
        "1 mark: loading in the lungs is not affected (97% in both)",
        "Max 4",
      ],
      model: `**Describe**: at 4 kPa, saturation falls from **55%** (low CO₂) to **40%** (high CO₂): the curve **shifts to the right**. At 12 kPa it is still **97%**.
**Explain**: CO₂ reacts with water in red blood cells (**carbonic anhydrase**) to give **H⁺**, which binds to haemoglobin and **lowers its affinity** for oxygen (the **Bohr shift**).
**Advantage**: active muscle makes more CO₂, so haemoglobin **unloads more oxygen** exactly where it is needed for aerobic respiration, while loading in the lungs is unchanged.`,
    },
    {
      id: "as-biology-8-4", part: "8.2", paper: "P2", cmd: "Describe", marks: 6,
      stem: null,
      q: "Describe how carbon dioxide produced by respiring cells is carried in the blood to the lungs.",
      scheme: [
        "1 mark: CO₂ diffuses into red blood cells",
        "1 mark: carbonic anhydrase catalyses CO₂ + H₂O to carbonic acid / H₂CO₃",
        "1 mark: carbonic acid dissociates to H⁺ and HCO₃⁻",
        "1 mark: HCO₃⁻ diffuses out into the plasma (most CO₂ carried this way)",
        "1 mark: Cl⁻ moves into the red blood cell (chloride shift) to balance the charge",
        "1 mark: H⁺ combines with haemoglobin forming haemoglobinic acid / buffers the blood (and causes O₂ release)",
        "1 mark: some CO₂ binds to haemoglobin (amine groups) forming carbaminohaemoglobin",
        "1 mark: a small amount dissolves in plasma",
        "Max 6",
      ],
      model: `1. CO₂ **diffuses** from respiring cells into the blood and into **red blood cells**.
2. **Carbonic anhydrase** catalyses CO₂ + H₂O -> **H₂CO₃** (carbonic acid), which dissociates into **H⁺ + HCO₃⁻**.
3. **HCO₃⁻** diffuses out into the **plasma**, where most CO₂ is carried. **Cl⁻** moves into the red cell to balance the charge: the **chloride shift**.
4. **H⁺** binds to haemoglobin, forming **haemoglobinic acid**; this **buffers** the blood and makes haemoglobin release oxygen.
5. Some CO₂ binds directly to haemoglobin as **carbaminohaemoglobin**, and a little **dissolves in the plasma**.
In the lungs, these reactions **reverse** and CO₂ diffuses into the alveoli.`,
    },
  ],
  games: [
    { name: "Valve Referee", idea: "A live pressure trace scrolls across the screen and students blow the whistle each time a heart valve opens or closes.", how: "Atrial, ventricular and aortic pressure lines move in real time; players tap the correct valve at each crossover point; the heart animation flows or stalls depending on their calls.", teaches: "8.3" },
    { name: "Oxygen Courier", idea: "Students are haemoglobin delivery vans moving between lungs and tissues with different pO₂ and CO₂ levels.", how: "At each stop they read the dissociation curve to decide how much O₂ to unload; a CO₂ cloud shifts the curve right; delivering the most O₂ to the busiest muscles wins.", teaches: "8.2" },
  ],
};

AS.chapters["9"] = {
  gaps: "The notes miss how to tell airway sections apart in photomicrographs, and the exam wording for surface area, diffusion distance and gradient at the alveoli.",
  quick: `**Must-know definitions**
- **Squamous epithelium**: a single layer of thin, flattened cells (alveolar wall), giving a short diffusion distance.
- **Ciliated epithelium**: cells with cilia that beat to move mucus up towards the throat.
- **Goblet cells**: secrete mucus that traps dust and pathogens.
- **Ventilation**: movement of air into and out of the lungs, which keeps a steep concentration gradient.

**Common mistakes**
- Saying alveoli have cilia or cartilage. They have **neither**; they have **elastic fibres**.
- Saying the alveolar wall is "one cell thick" without saying the **capillary wall** is also one cell thick.
- Saying elastic fibres "contract". They **stretch** during inhalation and **recoil** to help push air out.

**Exam technique**
- Identification clues: **C-shaped cartilage rings** = trachea; **plates of cartilage** = bronchus; **no cartilage, smooth muscle, ciliated epithelium** = bronchiole; thin walls, air spaces = alveoli.
- For "adapted for gas exchange" give three ideas: **large surface area**, **short diffusion distance**, **steep gradient** (ventilation + blood flow), each linked to faster diffusion.
- Magnification questions using a scale bar or known size may appear here: same M = I / A rules as chapter 1.`,
  questions: [
    {
      id: "as-biology-9-1", part: "9.1", paper: "P2", cmd: "State", marks: 2,
      stem: null,
      q: "State the function of (a) goblet cells and (b) cilia in the trachea.",
      scheme: [
        "(a) 1 mark: secrete mucus, which traps dust / pathogens / particles",
        "(b) 1 mark: beat / move to sweep mucus (with trapped particles) up to the throat / away from the lungs",
      ],
      model: `(a) **Goblet cells** secrete **mucus**, which **traps** dust, bacteria and other particles.
(b) **Cilia** beat in a coordinated way to **sweep the mucus up** towards the throat, away from the lungs.`,
    },
    {
      id: "as-biology-9-2", part: "9.1", paper: "P2", cmd: "Identify", marks: 4,
      stem: "A photomicrograph shows a transverse section of an airway. It has a lining of ciliated epithelium, a ring of smooth muscle and no cartilage. Its actual diameter is 0.8 mm. On the photomicrograph its diameter is 40 mm.",
      q: "(a) Identify the airway. Give two reasons for your answer. [3]\n(b) Calculate the magnification of the photomicrograph. [1]",
      scheme: [
        "(a) 1 mark: bronchiole",
        "(a) 1 mark: no cartilage (so not trachea or bronchus)",
        "(a) 1 mark: ciliated epithelium / smooth muscle present (so not an alveolus)",
        "(a) Allow small diameter (less than 1 mm) as a reason",
        "(b) 1 mark: 40 / 0.8 = x50",
      ],
      model: `(a) **Bronchiole**.
- It has **no cartilage**, so it is not the trachea (C-shaped rings) or a bronchus (plates).
- It has **ciliated epithelium and smooth muscle**, so it is not an alveolus.

(b) M = I / A = 40 mm / 0.8 mm = **x50**.`,
    },
    {
      id: "as-biology-9-3", part: "9.1", paper: "P2", cmd: "Explain", marks: 2,
      stem: null,
      q: "Explain the role of elastic fibres in the walls of the alveoli.",
      scheme: [
        "1 mark: stretch when the alveoli fill with air during inhalation (prevents bursting)",
        "1 mark: recoil during exhalation, helping to push air out / expel air",
      ],
      model: `The **elastic fibres stretch** as the alveoli fill with air when breathing in, so the alveoli do not burst. When breathing out they **recoil**, helping to **push air out** of the alveoli.`,
    },
    {
      id: "as-biology-9-4", part: "9.1", paper: "P2", cmd: "Explain", marks: 6,
      stem: null,
      q: "Explain how the structure of the alveoli and their blood supply allows efficient gas exchange.",
      scheme: [
        "1 mark: millions of alveoli give a very large surface area",
        "1 mark: alveolar wall is squamous epithelium, one cell thick / thin",
        "1 mark: capillary wall (endothelium) is one cell thick, so short diffusion distance",
        "1 mark: dense capillary network around each alveolus",
        "1 mark: blood flow carries O₂ away and brings CO₂, maintaining a steep concentration gradient",
        "1 mark: ventilation replaces air in the alveoli, maintaining the gradient",
        "1 mark: capillaries narrow so red blood cells pass slowly / close to the wall",
        "1 mark: moist lining so gases dissolve before diffusing",
        "Max 6; reward linking each feature to faster diffusion",
      ],
      model: `Rate of diffusion depends on **surface area**, **distance** and **gradient**:
- **Surface area**: millions of alveoli give a **very large surface area**, with a **dense capillary network** around each one.
- **Distance**: the alveolar wall is **squamous epithelium** (one thin cell) and the **capillary endothelium** is also one cell thick, so the **diffusion distance is short**. Capillaries are so narrow that red blood cells are squeezed against the wall.
- **Gradient**: **ventilation** brings in air high in O₂ and removes CO₂, while **blood flow** carries O₂ away and brings CO₂, so **steep concentration gradients** are maintained.
- The lining is **moist**, so gases dissolve before diffusing across.`,
    },
  ],
  games: [
    { name: "Airway Detective", idea: "Students are shown stylised cross-sections and must identify trachea, bronchus, bronchiole or alveolus from tissue clues.", how: "Each section reveals clues one at a time (cartilage shape, cilia, goblet cells, muscle); fewer clues used means more points, and players must justify the answer with one feature before scoring.", teaches: "9.1" },
    { name: "Fick's Lung Builder", idea: "Players design an imaginary lung by spending a budget on surface area, thinner walls, capillary density and ventilation rate.", how: "The game simulates oxygen uptake from the design; players see which change gives the biggest gain and must explain it using surface area, distance and gradient.", teaches: "9.1" },
  ],
};

AS.chapters["10"] = {
  gaps: "The notes miss exam definitions (pathogen, vector, antibiotic), the social and economic reasons each disease is hard to control, and describing incidence or resistance data with figures.",
  quick: `**Must-know definitions**
- **Pathogen**: an organism that causes disease (bacterium, virus, protoctist, fungus).
- **Vector**: an organism that carries a pathogen from one host to another without itself having the disease (e.g. female *Anopheles* mosquito for malaria).
- **Antibiotic**: a substance that kills or inhibits the growth of bacteria without harming the host's cells.
- **Antibiotic resistance**: bacteria are no longer killed or inhibited by an antibiotic that used to work.

**Common mistakes**
- Saying antibiotics "build up immunity" in the patient. **Bacteria** become resistant, not people.
- Saying the antibiotic **causes** the mutation. Mutations are **random**; the antibiotic is the **selection pressure**.
- Saying HIV kills people directly. HIV destroys **T-helper cells**; people die from **opportunistic infections** (e.g. TB) once AIDS develops.
- Calling malaria a bacterium or virus. *Plasmodium* is a **protoctist**.

**Exam technique**
- Control questions: link each method to **breaking transmission** (clean water stops faecal-oral route; nets stop the vector biting).
- Social and economic factors: poverty, overcrowding, poor sanitation, cost of drugs, access to clinics, war or natural disasters.
- Data: describe the trend with years and percentages, then explain using selection.`,
  questions: [
    {
      id: "as-biology-10-1", part: "10.1", paper: "P2", cmd: "State", marks: 2,
      stem: null,
      q: "Name the pathogen that causes tuberculosis (TB) and state one way in which it is transmitted.",
      scheme: [
        "1 mark: Mycobacterium tuberculosis (or M. bovis)",
        "1 mark: airborne droplets from coughing / sneezing by an infected person; or drinking unpasteurised milk / meat from infected cattle (M. bovis)",
      ],
      model: `- Pathogen: ***Mycobacterium tuberculosis*** (a bacterium).
- Transmission: **airborne droplets** released when an infected person **coughs or sneezes**, breathed in by others.`,
    },
    {
      id: "as-biology-10-2", part: "10.1", paper: "P2", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain why malaria is difficult to control.",
      scheme: [
        "1 mark each, max 3:",
        "Plasmodium lives inside host cells (liver / red blood cells), so it is hidden from the immune system / drugs",
        "Plasmodium has resistance to (some) antimalarial drugs",
        "mosquitoes have become resistant to insecticides",
        "mosquitoes breed in any small area of standing water, hard to drain all",
        "vaccines are only partly effective / antigens change (antigenic variation)",
        "people in affected areas may not afford nets / drugs; poor access to health care",
      ],
      model: `- *Plasmodium* spends much of its life **inside liver cells and red blood cells**, so it is **hidden** from the immune system and many drugs.
- *Plasmodium* has evolved **resistance to antimalarial drugs**, and mosquitoes to **insecticides**.
- The **vector** breeds in any **small pool of standing water**, so it is very hard to remove all breeding sites, especially where people cannot afford nets and treatment.`,
    },
    {
      id: "as-biology-10-3", part: "10.2", paper: "P2", cmd: "Describe and explain", marks: 4,
      stem: "A hospital recorded the percentage of Staphylococcus aureus samples resistant to an antibiotic: 2010, 5%; 2012, 9%; 2014, 14%; 2016, 22%; 2018, 31%; 2020, 40%.",
      q: "Describe and explain the trend in the data.",
      scheme: [
        "1 mark: resistance increased from 5% in 2010 to 40% in 2020 (eight times / increase speeds up)",
        "1 mark: a random mutation gave some bacteria resistance (e.g. an enzyme that breaks down the antibiotic)",
        "1 mark: the antibiotic acts as a selection pressure, killing non-resistant bacteria",
        "1 mark: resistant bacteria survive, reproduce and pass on the allele, so its frequency rises",
        "1 mark: resistance genes on plasmids can pass to other bacteria (horizontal transmission)",
        "1 mark: overuse / not finishing courses increases selection",
        "Max 4",
      ],
      model: `**Describe**: resistance rose every year recorded, from **5% in 2010 to 40% in 2020**, and the rise got faster (4 percentage points from 2010-2012, 9 from 2018-2020).
**Explain**:
- A **random mutation** gave some bacteria a resistance allele.
- Using the antibiotic is a **selection pressure**: non-resistant bacteria are killed, resistant ones **survive and reproduce**, passing the allele on, so its **frequency increases**.
- The resistance gene may be on a **plasmid**, which can pass to other bacteria, so it spreads even faster, especially with **overuse** of the antibiotic.`,
    },
    {
      id: "as-biology-10-4", part: "10.2", paper: "P2", cmd: "Explain", marks: 4,
      stem: null,
      q: "Explain how penicillin kills bacteria and why it has no effect on viruses.",
      scheme: [
        "1 mark: penicillin inhibits the enzymes that form cross-links in peptidoglycan (cell wall)",
        "1 mark: as the bacterium grows, the wall is weak / cannot withstand pressure",
        "1 mark: water enters by osmosis and the cell bursts (lysis)",
        "1 mark: only works on growing / dividing bacteria",
        "1 mark: viruses have no cell wall / peptidoglycan (and no enzymes or ribosomes of their own), so there is nothing for penicillin to act on",
        "Max 4",
      ],
      model: `- Penicillin **inhibits the enzymes** that make **cross-links** in the **peptidoglycan** cell wall.
- When the bacterium grows, new wall is weak, so water enters by **osmosis** and the cell **bursts**. This only happens in **growing** bacteria.
- **Viruses** have **no cell wall** (and no metabolism, enzymes or ribosomes of their own), so there is **no target** for penicillin.`,
    },
    {
      id: "as-biology-10-5", part: "10.1", paper: "P2", cmd: "Describe", marks: 6,
      stem: null,
      q: "Describe how HIV is transmitted and outline the measures used to reduce its spread.",
      scheme: [
        "Transmission, max 3:",
        "1 mark: unprotected sexual intercourse (exchange of body fluids)",
        "1 mark: blood: sharing needles (drug users) / unscreened blood transfusion",
        "1 mark: mother to baby: across the placenta / at birth / in breast milk",
        "Control, max 3:",
        "1 mark: condoms / education about safe sex",
        "1 mark: screening donated blood / heat treatment of blood products",
        "1 mark: needle exchange / not sharing needles",
        "1 mark: antiretroviral drugs reduce viral load and the chance of transmission (including in pregnancy)",
        "1 mark: testing and contact tracing",
        "Max 6",
      ],
      model: `**Transmission** (HIV is passed in body fluids):
- **Unprotected sexual intercourse**.
- **Blood**: sharing **needles**, or transfusion of **unscreened blood**.
- **Mother to baby**: across the placenta, during birth or in **breast milk**.

**Control** (each method breaks a route):
- **Condoms** and education about safe sex.
- **Screening donated blood**; needle-exchange schemes.
- **Antiretroviral drugs** lower the amount of virus in the body, so the person is much less likely to pass it on, including to a baby during pregnancy.
- **Testing** and **contact tracing**, so people know their status.`,
    },
  ],
  games: [
    { name: "Outbreak Island", idea: "A map of an invented island where cholera, malaria, TB and HIV cases appear; students spend a limited budget on control measures.", how: "Each measure (clean water, nets, BCG, condoms, drugs) only blocks one transmission route; players must match measures to diseases and watch case numbers respond over simulated months, then explain their choices.", teaches: "10.1" },
    { name: "Resistance Petri Dash", idea: "A colony of bacteria on a virtual agar plate where each round of antibiotic kills most cells, leaving random mutants.", how: "Students choose dose and whether patients finish the course; they track allele frequency on a live graph and see plasmid transfer spread resistance to a second species.", teaches: "10.2" },
  ],
};

AS.chapters["11"] = {
  gaps: "The notes miss autoimmune disease (myasthenia gravis), the difference between clonal selection and clonal expansion, and how to read antibody concentration graphs.",
  quick: `**Must-know definitions**
- **Antigen**: a molecule (often a glycoprotein) that triggers an immune response, recognised as non-self.
- **Clonal selection**: the B or T cell with receptors **complementary** to the antigen is selected. **Clonal expansion**: it then divides rapidly by **mitosis**.
- **Autoimmune disease**: the immune system fails to distinguish self from non-self and attacks the body's own cells (e.g. **myasthenia gravis**: antibodies against acetylcholine receptors at neuromuscular junctions).
- **Herd immunity**: enough of a population is immune that the pathogen cannot spread, protecting the unvaccinated.

**Common mistakes**
- Saying antibodies "kill" pathogens. They **agglutinate**, **neutralise toxins** and **mark** pathogens for phagocytes.
- Saying vaccines contain antibodies. Vaccines contain **antigens**; injecting **antibodies** is passive immunity.
- Saying memory cells "remember". They are long-lived cells that respond **faster** on second exposure.

**Exam technique**
- Antibody graphs: compare the **lag time**, **peak concentration** and **duration** of the primary and secondary responses, with figures.
- Order the response: phagocytosis and antigen presentation -> T-helper cells release cytokines -> B cell clonal selection and expansion -> plasma cells and memory cells.`,
  questions: [
    {
      id: "as-biology-11-1", part: "11.2", paper: "P2", cmd: "Distinguish", marks: 2,
      stem: null,
      q: "Distinguish between active immunity and passive immunity.",
      scheme: [
        "1 mark: active: the body's own lymphocytes make antibodies (after exposure to an antigen), memory cells produced, long-term",
        "1 mark: passive: antibodies are given / received from another source, no memory cells, short-term",
      ],
      model: `- **Active immunity**: the person's **own B lymphocytes** make antibodies after meeting an **antigen** (infection or vaccine), and **memory cells** are made, so it is **long-lasting**.
- **Passive immunity**: **ready-made antibodies** are received (across the placenta, in breast milk, or by injection); **no memory cells** are made, so it is **short-lived**.`,
    },
    {
      id: "as-biology-11-2", part: "11.1", paper: "P2", cmd: "Explain", marks: 3,
      stem: null,
      q: "Myasthenia gravis is an autoimmune disease that causes muscle weakness. Explain how it causes this.",
      scheme: [
        "1 mark: the immune system makes antibodies against self antigens / the body's own acetylcholine receptors",
        "1 mark: (at the neuromuscular junction) the antibodies block / cause destruction of the receptors",
        "1 mark: acetylcholine cannot bind, so fewer / no action potentials (depolarisation) in the muscle fibre",
        "1 mark: so muscles contract weakly",
        "Max 3",
      ],
      model: `- The immune system fails to recognise **self**, and **B lymphocytes** make antibodies against the body's own **acetylcholine receptors** at **neuromuscular junctions**.
- The antibodies **block** the receptors and cause them to be **destroyed**.
- So **acetylcholine cannot bind**, fewer **action potentials** are produced in the muscle fibres, and the muscles **contract weakly**.`,
    },
    {
      id: "as-biology-11-3", part: "11.2", paper: "P2", cmd: "Describe and explain", marks: 4,
      stem: "A child received a vaccine on day 0 and a booster on day 60. After the first dose, antibody concentration started rising on day 7 and peaked at 15 au on day 14. After the booster, it started rising on day 62 and peaked at 140 au on day 66, staying high for longer.",
      q: "Describe and explain the differences between the responses to the first dose and the booster.",
      scheme: [
        "1 mark: booster response is faster: rise after 2 days compared with 7 days (peak day 6 after booster compared with day 14)",
        "1 mark: booster response is larger: 140 au compared with 15 au / about 9 times higher, and lasts longer",
        "1 mark: first dose: time needed for clonal selection and expansion of B cells (and T-helper activation)",
        "1 mark: memory cells were made after the first dose",
        "1 mark: on the booster, memory cells recognise the antigen and divide rapidly into many plasma cells, which secrete antibodies",
        "Max 4",
      ],
      model: `**Describe**: after the booster, antibodies appear **sooner** (2 days compared with 7), reach a **much higher peak** (**140 au** compared with **15 au**, about 9 times higher) and stay high **for longer**.
**Explain**:
- After the first dose (the **primary response**), it takes time for the right B cells to be found (**clonal selection**) and divide (**clonal expansion**). Some become **plasma cells**, others **memory cells**.
- At the booster (**secondary response**), the many **memory cells** recognise the antigen at once and divide rapidly into **plasma cells**, so more antibody is made faster.`,
    },
    {
      id: "as-biology-11-4", part: "11.1", paper: "P2", cmd: "Describe", marks: 6,
      stem: null,
      q: "Describe the roles of phagocytes and lymphocytes in the immune response to bacteria entering the body for the first time.",
      scheme: [
        "1 mark: neutrophils / macrophages engulf bacteria by phagocytosis, digested by enzymes from lysosomes",
        "1 mark: macrophages present the bacterial antigens on their surface (antigen-presenting cells)",
        "1 mark: T-helper cells with complementary receptors bind and are activated (clonal selection)",
        "1 mark: T-helper cells release cytokines, which stimulate B cells (and macrophages / T-killer cells)",
        "1 mark: B cell with complementary antibody receptors is selected (clonal selection)",
        "1 mark: B cells divide by mitosis (clonal expansion)",
        "1 mark: forming plasma cells that secrete antibodies specific to the antigen",
        "1 mark: and memory cells that remain in the blood for a long time",
        "Max 6",
      ],
      model: `1. **Neutrophils** and **macrophages** engulf bacteria by **phagocytosis** and digest them with **lysosome enzymes**.
2. Macrophages **present the bacterial antigens** on their cell surface.
3. **T-helper cells** with **complementary receptors** bind to the presented antigens and are activated; they divide and release **cytokines**.
4. Cytokines stimulate the **B lymphocyte** whose receptors are **complementary** to the antigen (**clonal selection**), which divides by **mitosis** (**clonal expansion**).
5. Some B cells become **plasma cells**, which **secrete antibodies** specific to the antigen; others become **memory cells** that stay in the blood for years.`,
    },
  ],
  games: [
    { name: "Clone Wars Clinic", idea: "A pathogen invades and students must find the one B cell (out of hundreds with random receptor shapes) that fits its antigen.", how: "Players scan receptor shapes, select the match, then decide how many divisions to run before symptoms appear; a second wave of the same pathogen tests whether they kept memory cells.", teaches: "11.1, 11.2" },
    { name: "Herd Shield", idea: "A town grid where a virus spreads from person to person; students choose who to vaccinate before release.", how: "Players have limited doses and must reach the herd-immunity threshold; scenarios add problems from the syllabus (antigenic variation, poor vaccine storage) and players explain why each one weakens the programme.", teaches: "11.2" },
  ],
};

// ===================================================================
// A LEVEL BIOLOGY (topics 12-19, Paper 4 style)
// ===================================================================

A.chapters["12"] = {
  gaps: "The notes miss the terms decarboxylation and dehydrogenation, the role of coenzymes, the respirometer control tube, and why yeast and mammal anaerobic pathways differ in reversibility.",
  quick: `**Must-know definitions**
- **Decarboxylation**: removal of CO₂ from a molecule (link reaction, Krebs cycle, ethanol pathway).
- **Dehydrogenation**: removal of hydrogen by a **dehydrogenase** enzyme, passed to NAD or FAD (which become reduced).
- **Coenzyme**: a non-protein molecule needed for an enzyme to work (NAD, FAD, coenzyme A).
- **Chemiosmosis**: movement of H⁺ down their gradient through **ATP synthase**, which makes ATP.

**Common mistakes**
- Saying glycolysis needs oxygen, or happens in the mitochondrion. It happens in the **cytoplasm** and is **anaerobic**.
- Saying oxygen "makes ATP". Oxygen is the **final electron acceptor**, combining with electrons and H⁺ to form water, which keeps the chain running.
- Saying lactate fermentation releases CO₂. Only the **ethanol** pathway releases CO₂.

**Exam technique**
- Respirometer: soda lime or KOH absorbs CO₂, so the movement shows **O₂ uptake**; a **control tube** with glass beads (same volume) corrects for temperature and pressure changes. Volume = π r² x distance.
- RQ = CO₂ ÷ O₂. Around 0.7 = lipid, 0.9 = protein, 1.0 = carbohydrate; above 1 = some anaerobic respiration.
- Long answers: give each stage its location, inputs and outputs, and name the enzyme type where you can.`,
  questions: [
    {
      id: "a-biology-12-1", part: "12.1", paper: "P4", cmd: "Calculate", marks: 3,
      stem: "Germinating castor oil seeds released 18.0 cm³ of carbon dioxide and used 25.2 cm³ of oxygen in one hour.",
      q: "(a) Calculate the respiratory quotient (RQ). [1]\n(b) Suggest which respiratory substrate the seeds are using. Explain your answer. [2]",
      scheme: [
        "(a) 1 mark: 18.0 / 25.2 = 0.71",
        "(b) 1 mark: lipid / fat / oil",
        "(b) 1 mark: RQ of lipid is about 0.7 / lipids contain more hydrogen relative to oxygen, so more O₂ is needed for each CO₂ released",
      ],
      model: `(a) RQ = CO₂ produced / O₂ used = 18.0 / 25.2 = **0.71**

(b) **Lipid** (the seeds' stored oil). Lipids have an RQ of about **0.7** because they contain **more hydrogen and less oxygen** than carbohydrates, so **more O₂ is needed** to oxidise them for each CO₂ released.`,
    },
    {
      id: "a-biology-12-2", part: "12.2", paper: "P4", cmd: "Describe and explain", marks: 5,
      stem: "Yeast was mixed with glucose and methylene blue at different temperatures. Methylene blue turns colourless when reduced. Time to decolourise: 25 °C, 300 s; 35 °C, 150 s; 45 °C, 90 s; 55 °C, no colour change after 600 s.",
      q: "(a) Explain why the methylene blue turns colourless. [2]\n(b) Describe and explain the results. [3]",
      scheme: [
        "(a) 1 mark: dehydrogenase enzymes remove hydrogen from substrates (in glycolysis / Krebs cycle) during respiration",
        "(a) 1 mark: methylene blue accepts the hydrogen / electrons (instead of NAD), so it is reduced",
        "(b) 1 mark: time falls from 300 s at 25 °C to 90 s at 45 °C, so rate of respiration increases (rate doubles from 25 to 35 °C)",
        "(b) 1 mark: more kinetic energy, more enzyme-substrate collisions / more enzyme-substrate complexes for dehydrogenases",
        "(b) 1 mark: no change at 55 °C because enzymes are denatured (active sites changed) / yeast cells killed, so no hydrogen released",
      ],
      model: `(a) During respiration, **dehydrogenase** enzymes remove **hydrogen** from substrates. Methylene blue acts as an **artificial hydrogen acceptor**, so it is **reduced** and turns colourless.

(b)
- **Describe**: the time to decolourise falls from **300 s at 25 °C** to **90 s at 45 °C**, so the rate of respiration increases (it **doubles** between 25 and 35 °C). At **55 °C** there is **no colour change** after 600 s.
- **Explain**: higher temperature gives molecules more **kinetic energy**, so more **enzyme-substrate complexes** form for the dehydrogenases. At 55 °C the enzymes are **denatured** (active sites change shape), so no hydrogen is released to reduce the dye.`,
    },
    {
      id: "a-biology-12-3", part: "12.2", paper: "P4", cmd: "Describe", marks: 6,
      stem: null,
      q: "Describe how ATP is produced by oxidative phosphorylation in a mitochondrion.",
      scheme: [
        "1 mark: reduced NAD / reduced FAD deliver hydrogen to the electron transport chain on the inner membrane / cristae",
        "1 mark: hydrogen splits into H⁺ (protons) and electrons",
        "1 mark: electrons pass along the chain of carriers, releasing energy",
        "1 mark: energy used to pump H⁺ from the matrix into the intermembrane space",
        "1 mark: creating a proton gradient / higher H⁺ concentration in the intermembrane space",
        "1 mark: H⁺ diffuse back into the matrix through ATP synthase (chemiosmosis)",
        "1 mark: ATP synthase makes ATP from ADP + Pi",
        "1 mark: oxygen is the final electron acceptor, combining with electrons and H⁺ to form water",
        "Max 6",
      ],
      model: `1. **Reduced NAD** and **reduced FAD** (from glycolysis, the link reaction and the Krebs cycle) give their hydrogen to the **electron transport chain** on the **cristae**.
2. The hydrogen splits into **H⁺** and **electrons**. The electrons pass along a series of **carriers**, releasing energy.
3. This energy is used to **pump H⁺** from the **matrix** into the **intermembrane space**, building a **proton gradient**.
4. H⁺ diffuse back into the matrix through **ATP synthase** (**chemiosmosis**), which makes **ATP from ADP + Pi**.
5. **Oxygen** is the **final electron acceptor**: it combines with electrons and H⁺ to form **water**, so the chain can keep running.`,
    },
    {
      id: "a-biology-12-4", part: "12.2", paper: "P4", cmd: "Explain", marks: 8,
      stem: null,
      q: "Explain why anaerobic respiration produces far less ATP per glucose than aerobic respiration, and compare how NAD is regenerated in mammalian muscle and in yeast.",
      scheme: [
        "1 mark: without oxygen there is no final electron acceptor, so the electron transport chain stops",
        "1 mark: so reduced NAD / FAD are not reoxidised and oxidative phosphorylation stops",
        "1 mark: link reaction and Krebs cycle stop (no NAD / FAD available)",
        "1 mark: only glycolysis continues: net 2 ATP per glucose (by substrate-linked phosphorylation), compared with about 30 or more aerobically",
        "1 mark: most energy remains in lactate / ethanol",
        "Mammals: 1 mark: pyruvate is reduced to lactate using reduced NAD (lactate dehydrogenase), regenerating NAD",
        "Mammals: 1 mark: reversible / lactate later converted back to pyruvate or glucose in the liver (oxygen debt)",
        "Yeast: 1 mark: pyruvate decarboxylated to ethanal, releasing CO₂",
        "Yeast: 1 mark: ethanal reduced to ethanol using reduced NAD (alcohol dehydrogenase), regenerating NAD; not reversible",
        "1 mark: NAD regenerated so glycolysis can continue",
        "Max 8, max 5 from either half",
      ],
      model: `**Why so little ATP**
- Without oxygen there is **no final electron acceptor**, so the **electron transport chain stops**.
- Reduced NAD and FAD cannot be **reoxidised**, so **oxidative phosphorylation**, the **link reaction** and the **Krebs cycle** all stop.
- Only **glycolysis** continues, giving a **net 2 ATP** per glucose by substrate-linked phosphorylation, compared with around 30 or more in aerobic respiration. Most of the energy stays locked in **lactate** or **ethanol**.

**Regenerating NAD** (so glycolysis can continue)
| | Mammalian muscle | Yeast |
|---|---|---|
| Reaction | Pyruvate **reduced to lactate** by **lactate dehydrogenase** | Pyruvate **decarboxylated to ethanal** (CO₂ released), then ethanal **reduced to ethanol** by **alcohol dehydrogenase** |
| Steps | One | Two |
| Reversible? | **Yes**: lactate is carried to the liver and converted back (oxygen debt) | **No**: ethanol and CO₂ are lost |

In both, **reduced NAD gives its hydrogen** to the end product, so **NAD is regenerated** and glycolysis keeps making 2 ATP.`,
    },
  ],
  games: [
    { name: "Mitochondrion Power Plant", idea: "Students run a mitochondrion like a hydroelectric dam, where H⁺ are water held behind the inner membrane.", how: "Players feed in reduced NAD and FAD, pump H⁺ with the electron transport chain and release them through ATP synthase turbines; cutting the oxygen supply jams the chain and players must switch to a fermentation pathway to keep glycolysis going.", teaches: "12.2" },
    { name: "RQ Detective", idea: "Each case gives gas exchange readings from a respirometer for a mystery organism (seed, hibernating animal, athlete).", how: "Students calculate RQ, decide the substrate or whether anaerobic respiration is happening, and correct the reading using the control tube before scoring.", teaches: "12.1" },
  ],
};

A.chapters["13"] = {
  gaps: "The notes miss how GP, RuBP and TP levels change when light or CO₂ is cut (a favourite data question), and careful Rf and 1/d² calculations.",
  quick: `**Must-know definitions**
- **Photolysis**: splitting of water by light energy in PSII: 2H₂O -> 4H⁺ + 4e⁻ + O₂.
- **Photophosphorylation**: making ATP using light energy (via an electron transport chain and chemiosmosis).
- **Limiting factor**: the factor in shortest supply that holds back the rate of a process.
- **Rf value** = distance moved by the pigment ÷ distance moved by the solvent front (no units, always less than 1).

**Common mistakes**
- Saying the light-independent stage happens "in the dark". It happens in light too; it just does not use light directly.
- Saying rubisco needs light. **Rubisco** keeps fixing CO₂ to RuBP for a short time after light goes off.
- Saying the product of the Calvin cycle is glucose. The direct product is **triose phosphate (TP)**.
- Using 1/d as light intensity. It is **1/d²** (inverse square), and only approximately.

**Exam technique**
- **Light off**: GP **rises** (still made, but not reduced: no ATP or reduced NADP), RuBP **falls** (used, not regenerated).
- **CO₂ low**: RuBP **rises** (not used), GP **falls** (not made, but still reduced to TP).
- Limiting factor graphs: on the rising part, the factor on the x-axis is limiting; where the line levels off, **another factor** is limiting.
- Practical: control temperature (water bath / heat shield), CO₂ (excess NaHCO₃), same plant, time to acclimatise, repeats.`,
  questions: [
    {
      id: "a-biology-13-1", part: "13.1", paper: "P4", cmd: "Calculate", marks: 3,
      stem: "Pigments from a leaf were separated by paper chromatography. The solvent front moved 9.0 cm. One pigment moved 4.2 cm.",
      q: "(a) Calculate the Rf value of the pigment. [2]\n(b) Explain why different pigments move different distances. [1]",
      scheme: [
        "(a) 1 mark: 4.2 / 9.0",
        "(a) 1 mark: 0.47 (no units)",
        "(b) 1 mark: pigments have different solubilities in the solvent (and / or different attraction to the paper), so more soluble ones are carried further",
      ],
      model: `(a) Rf = distance moved by pigment / distance moved by solvent = 4.2 / 9.0 = **0.47**

(b) Each pigment has a different **solubility in the solvent** (and attraction to the paper), so the **more soluble** pigments are carried **further** up the paper.`,
    },
    {
      id: "a-biology-13-2", part: "13.1", paper: "P4", cmd: "Explain", marks: 4,
      stem: "Algae were kept in bright light with plenty of CO₂, then the light was switched off at 10 minutes. The concentrations of glycerate 3-phosphate (GP) and ribulose bisphosphate (RuBP) were measured. After 10 minutes, GP rose and RuBP fell.",
      q: "Explain these changes in GP and RuBP concentration after the light was switched off.",
      scheme: [
        "1 mark: no light, so the light-dependent reactions stop / no ATP or reduced NADP produced",
        "1 mark: GP cannot be reduced to triose phosphate (needs ATP and reduced NADP), so GP accumulates",
        "1 mark: rubisco still fixes CO₂ to RuBP, forming GP, for a short time",
        "1 mark: RuBP is not regenerated from TP (needs ATP), so RuBP is used up and falls",
      ],
      model: `- With no light, the **light-dependent reactions stop**, so **no ATP or reduced NADP** is made.
- **GP rises**: **rubisco** still combines CO₂ with RuBP to make GP, but GP **cannot be reduced to triose phosphate** without ATP and reduced NADP, so it builds up.
- **RuBP falls**: it is still being **used** by rubisco, but **regenerating RuBP from TP needs ATP**, so it is not replaced.`,
    },
    {
      id: "a-biology-13-3", part: "13.1", paper: "P4", cmd: "Describe", marks: 6,
      stem: null,
      q: "Describe how ATP and reduced NADP are produced in the light-dependent reactions of photosynthesis.",
      scheme: [
        "1 mark: light absorbed by photosystem II excites electrons (in chlorophyll a at the reaction centre)",
        "1 mark: excited electrons pass to an electron acceptor and along an electron transport chain (in thylakoid membrane)",
        "1 mark: energy released is used to pump H⁺ into the thylakoid space, forming a proton gradient",
        "1 mark: H⁺ diffuse back through ATP synthase, making ATP from ADP + Pi (chemiosmosis / photophosphorylation)",
        "1 mark: photolysis of water replaces the electrons lost from PSII, releasing H⁺ and O₂",
        "1 mark: light excites electrons in photosystem I",
        "1 mark: electrons from PSI combine with H⁺ to reduce NADP (forming reduced NADP)",
        "1 mark: cyclic photophosphorylation: electrons from PSI return to PSI, making ATP only",
        "Max 6",
      ],
      model: `**Non-cyclic photophosphorylation** (thylakoid membranes):
1. Light is absorbed by **photosystem II** and **excites electrons** in chlorophyll a at the reaction centre.
2. The electrons pass along an **electron transport chain**; the energy released **pumps H⁺** into the thylakoid space.
3. H⁺ diffuse back through **ATP synthase**, making **ATP** (**chemiosmosis**).
4. **Photolysis** of water replaces the electrons lost from PSII, releasing **H⁺** and **O₂**.
5. Light excites electrons in **photosystem I**; these electrons and H⁺ **reduce NADP** to **reduced NADP**.

**Cyclic photophosphorylation**: electrons from PSI return to PSI via the chain, making **extra ATP only** (no reduced NADP, no O₂).`,
    },
    {
      id: "a-biology-13-4", part: "13.2", paper: "P4", cmd: "Explain", marks: 7,
      stem: "A student in Mahebourg counted bubbles of gas released by a piece of Cabomba at different distances from a lamp, in a dilute sodium hydrogencarbonate solution. Bubbles per minute: 10 cm, 52; 15 cm, 51; 20 cm, 36; 30 cm, 18; 40 cm, 9.",
      q: "(a) Light intensity is proportional to 1/d². Calculate the relative light intensity at 25 cm (give your answer as 1/d² x 10⁴). [1]\n(b) Explain why the rate hardly changes between 10 cm and 15 cm. [2]\n(c) Describe how the student should control other variables and make the results more reliable. [4]",
      scheme: [
        "(a) 1 mark: 1/625 = 0.0016, so 16",
        "(b) 1 mark: light intensity is no longer the limiting factor",
        "(b) 1 mark: another factor, e.g. CO₂ concentration / temperature (or enzyme / chlorophyll amount), is limiting",
        "(c) 1 mark: temperature: place a glass water tank / heat shield between lamp and plant, or use an LED; check with a thermometer",
        "(c) 1 mark: CO₂: use the same concentration of NaHCO₃ in excess / same volume",
        "(c) 1 mark: same piece of Cabomba / same length; leave to acclimatise for a few minutes at each distance before counting",
        "(c) 1 mark: darkened room so the lamp is the only light source",
        "(c) 1 mark: repeat counts at each distance (3 times) and calculate means / measure volume of gas (photosynthometer) instead of bubbles as bubbles vary in size",
        "(c) Max 4",
      ],
      model: `(a) 1/25² = 1/625 = 0.0016, so **16** (x 10⁴).

(b) Between 10 and 15 cm the rate stays at about **52 bubbles per minute**, so **light is no longer the limiting factor**; another factor, such as **CO₂ concentration** or **temperature**, is now limiting.

(c)
- **Temperature**: put a **water tank or heat shield** between the lamp and the plant (or use an LED) and check the water temperature with a thermometer.
- **CO₂**: use the **same concentration** of sodium hydrogencarbonate, in **excess**.
- Use the **same piece of Cabomba**, work in a **darkened room**, and let the plant **acclimatise** for a few minutes at each new distance.
- **Reliability**: repeat the count three times at each distance and use the **mean**; better still, collect the gas and measure its **volume** in a photosynthometer, because bubbles vary in size.`,
    },
  ],
  games: [
    { name: "Calvin Cycle Valves", idea: "A pipe network of the Calvin cycle where GP, TP and RuBP are coloured liquids in tanks.", how: "Students toggle the light and CO₂ supply and predict which tanks will fill or drain before running the simulation; points for correct predictions and for explaining which input (ATP, reduced NADP, CO₂) each pipe needs.", teaches: "13.1" },
    { name: "Greenhouse Tycoon Mauritius", idea: "Players manage a hydroponic greenhouse growing lettuce, choosing lighting, heating and CO₂ enrichment each season.", how: "Each upgrade costs money; the yield graph shows which factor is limiting, so players learn that raising a non-limiting factor wastes money; they justify each purchase from the graph.", teaches: "13.2" },
  ],
};

A.chapters["14"] = {
  gaps: "The notes miss why glucose appears in urine when blood glucose is very high (co-transporters saturated), why proteins are not filtered, and how to spot negative feedback on hormone data.",
  quick: `**Must-know definitions**
- **Negative feedback**: a change from the set point is detected and the response **reverses** the change, returning the value towards the set point.
- **Ultrafiltration**: filtering of blood under high **hydrostatic pressure** in the glomerulus, separating small molecules from cells and large proteins.
- **Selective reabsorption**: useful substances (all glucose, amino acids, most water and ions) are taken back into the blood from the nephron.
- **Osmoreceptors**: cells in the hypothalamus that detect changes in the water potential of the blood.

**Common mistakes**
- Saying proteins are not filtered "because they are too big" only. Also say the **basement membrane** is the filter.
- Saying ADH makes the kidney "absorb more water". Be precise: ADH makes the **collecting duct** walls more permeable by inserting **aquaporins**.
- Mixing up glycogen, glucagon and glycogenesis. Glucag**on** is the hormone; glycogen**esis** makes glycogen; glycogen**olysis** breaks it down.
- Saying stomata open because guard cells "fill with air".

**Exam technique**
- Glucose in urine: above about 10 mmol dm⁻³ the **co-transporter proteins** in the PCT are **saturated**, so not all glucose can be reabsorbed.
- cAMP pathways: hormone -> receptor -> G protein -> adenylyl cyclase -> cAMP -> protein kinase -> **cascade** (amplification).
- Plant questions: link K⁺ movement -> water potential -> osmosis -> turgor -> pore opens or closes.`,
  questions: [
    {
      id: "a-biology-14-1", part: "14.1", paper: "P4", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain how the cells lining the proximal convoluted tubule are adapted for selective reabsorption.",
      scheme: [
        "1 mark each, max 3 (feature + function):",
        "microvilli give a large surface area for reabsorption",
        "many mitochondria provide ATP for active transport (Na⁺/K⁺ pumps on the side next to the blood)",
        "many co-transporter proteins to take up glucose / amino acids with Na⁺",
        "tightly joined cells so substances must pass through the cells (not between them)",
      ],
      model: `- **Microvilli** on the surface facing the lumen give a **large surface area** for reabsorption.
- **Many mitochondria** supply **ATP** for the **Na⁺/K⁺ pumps** on the blood side, which keep Na⁺ low inside the cell.
- **Co-transporter proteins** use this Na⁺ gradient to carry **glucose and amino acids** into the cell with Na⁺.`,
    },
    {
      id: "a-biology-14-2", part: "14.1", paper: "P4", cmd: "Describe and explain", marks: 4,
      stem: "Glucose was measured in the blood plasma and urine of volunteers. When plasma glucose was between 0 and 10 mmol dm⁻³, no glucose was found in the urine. Above about 10 mmol dm⁻³, the glucose in the urine rose steadily as plasma glucose increased.",
      q: "Describe and explain these results.",
      scheme: [
        "1 mark: below 10 mmol dm⁻³ no glucose in urine; above it, glucose in urine rises with plasma glucose",
        "1 mark: glucose is filtered into the filtrate (in proportion to plasma concentration)",
        "1 mark: below 10 mmol dm⁻³ all glucose is reabsorbed in the PCT (by co-transport with Na⁺)",
        "1 mark: above 10, the co-transporter proteins are saturated / working at maximum rate / limited number",
        "1 mark: so excess glucose stays in the filtrate and is lost in urine",
        "Max 4",
      ],
      model: `**Describe**: no glucose appears in the urine until plasma glucose reaches about **10 mmol dm⁻³**; above that, urine glucose **rises steadily**.
**Explain**:
- Glucose is small, so it is **filtered** into the nephron; the higher the plasma level, the more is filtered.
- Below 10 mmol dm⁻³, **all** of it is **reabsorbed** in the PCT by **co-transporter proteins** with Na⁺.
- Above 10 mmol dm⁻³, the **co-transporters are saturated** (there is a limited number), so the extra glucose cannot be reabsorbed and is **lost in the urine**.`,
    },
    {
      id: "a-biology-14-3", part: "14.1", paper: "P4", cmd: "Explain", marks: 6,
      stem: null,
      q: "After a meal, blood glucose concentration rises. Explain how it is returned to normal.",
      scheme: [
        "1 mark: rise detected by beta cells in the islets of Langerhans (pancreas)",
        "1 mark: beta cells secrete insulin into the blood",
        "1 mark: insulin binds to (specific) receptors on liver / muscle cells",
        "1 mark: more GLUT4 transporter proteins are inserted into the cell surface membrane (vesicles fuse) in muscle cells, so more glucose uptake by facilitated diffusion",
        "1 mark: enzymes activated to convert glucose to glycogen (glycogenesis) in liver and muscle",
        "1 mark: rate of respiration of glucose increases / glucose converted to fat",
        "1 mark: negative feedback: as glucose falls, less insulin secreted",
        "1 mark: alpha cells secrete less glucagon",
        "Max 6",
      ],
      model: `1. **Receptor**: the rise is detected by **β cells** in the **islets of Langerhans** in the pancreas.
2. **Response**: β cells secrete **insulin** into the blood (and α cells secrete less **glucagon**).
3. Insulin binds to **specific receptors** on liver and muscle cells:
   - in muscle cells, vesicles containing **GLUT4** transporters fuse with the membrane, so more glucose enters by **facilitated diffusion**;
   - enzymes are activated that convert glucose to **glycogen** (**glycogenesis**);
   - cells **respire more glucose**.
4. Blood glucose falls back to the set point; less insulin is then secreted. This is **negative feedback**.`,
    },
    {
      id: "a-biology-14-4", part: "14.1", paper: "P4", cmd: "Explain", marks: 4,
      stem: "A runner training in the heat in Port Louis sweats heavily and drinks little water.",
      q: "Explain how the runner's body reduces the volume of water lost in urine.",
      scheme: [
        "1 mark: water potential of the blood falls / becomes more negative; detected by osmoreceptors in the hypothalamus",
        "1 mark: posterior pituitary releases more ADH into the blood",
        "1 mark: ADH binds to receptors on collecting duct cells, causing vesicles containing aquaporins to fuse with the membrane",
        "1 mark: collecting duct more permeable to water, so more water reabsorbed by osmosis into the (low water potential) medulla / blood",
        "1 mark: small volume of concentrated urine",
        "Max 4",
      ],
      model: `1. Sweating lowers the **water potential of the blood**, which is detected by **osmoreceptors** in the **hypothalamus**.
2. The **posterior pituitary** releases more **ADH**.
3. ADH binds to receptors on **collecting duct** cells, so vesicles containing **aquaporins** fuse with the membrane, making it **more permeable to water**.
4. More water moves by **osmosis** into the low water potential tissue of the **medulla** and back into the blood, so a **small volume of concentrated urine** is produced.`,
    },
    {
      id: "a-biology-14-5", part: "14.2", paper: "P4", cmd: "Explain", marks: 6,
      stem: null,
      q: "Explain how stomata open in the light, and how abscisic acid (ABA) causes them to close when a plant is short of water.",
      scheme: [
        "Opening, max 3:",
        "1 mark: ATP-powered proton pumps move H⁺ out of guard cells",
        "1 mark: K⁺ channels open and K⁺ enters guard cells",
        "1 mark: water potential of guard cells falls, water enters by osmosis",
        "1 mark: guard cells become turgid; thicker inner wall means they bend apart, opening the pore",
        "Closing, max 3:",
        "1 mark: ABA made in water stress, binds to receptors on guard cell membranes",
        "1 mark: Ca²⁺ enters the cytoplasm, acting as a second messenger",
        "1 mark: ion channels open so K⁺ (and other ions) leave guard cells / proton pumps inhibited",
        "1 mark: water potential rises, water leaves by osmosis, guard cells become flaccid, stomata close, reducing water loss",
        "Max 6",
      ],
      model: `**Opening (light)**
1. **Proton pumps**, using ATP, move **H⁺ out** of the guard cells.
2. This makes the inside more negative, so **K⁺ enters** through channels.
3. The **water potential** of the guard cells falls, so **water enters by osmosis**.
4. The guard cells become **turgid**; their **thicker inner walls** make them bend apart, so the **stoma opens**.

**Closing (ABA, water stress)**
1. **ABA** is made and binds to **receptors** on guard cell membranes.
2. **Ca²⁺** enters the cytoplasm and acts as a **second messenger**.
3. Ion channels open, so **K⁺ and other ions leave**; the proton pumps are inhibited.
4. The water potential rises, **water leaves by osmosis**, the guard cells become **flaccid** and the **stoma closes**, reducing water loss by transpiration.`,
    },
  ],
  games: [
    { name: "Nephron Sorting Office", idea: "Molecules arrive at the glomerulus and students route them through filter, tubule and collecting duct like parcels in a sorting office.", how: "Players set filter pore size, number of glucose carriers and ADH level; scenarios (big meal, dehydration, diabetes) change the inputs, and wrong settings let glucose or protein end up in the urine.", teaches: "14.1" },
    { name: "Guard Cell Balloon", idea: "Two inflatable guard cells must open and close a stoma to keep a plant alive through a simulated day and drought.", how: "Players pump K⁺ in or out and trigger ABA; the plant scores for CO₂ taken in but loses health for water lost; a drought event forces them to trade off photosynthesis against wilting.", teaches: "14.2" },
  ],
};

A.chapters["15"] = {
  gaps: "The notes miss the menstrual cycle hormones and how the contraceptive pill works, taste bud chemoreceptors as the model sensory receptor, and the roles of ATP in muscle contraction.",
  quick: `**Must-know definitions**
- **Threshold**: the minimum depolarisation needed to open enough voltage-gated Na⁺ channels to trigger an action potential.
- **Refractory period**: the time after an action potential when a new one cannot be triggered (Na⁺ channels inactive), so impulses are discrete and travel one way.
- **Chemoreceptor**: a receptor cell that responds to chemicals. In a **taste bud**, Na⁺ from salty food enters the receptor cell, depolarising it (receptor potential); above threshold, it releases neurotransmitter to a sensory neurone.
- **Menstrual cycle hormones**: FSH and LH (anterior pituitary), oestrogen and progesterone (ovary). An **LH surge** triggers ovulation.

**Common mistakes**
- Saying the impulse "jumps" from node to node with no reason. Say **myelin insulates**, so **depolarisation only happens at nodes of Ranvier**.
- Saying a bigger stimulus gives a bigger action potential. It gives **more frequent** action potentials.
- Saying myosin heads need ATP to bind. ATP is needed to **detach** the head and to **re-cock** it, and for Ca²⁺ pumping back into the sarcoplasmic reticulum.

**Exam technique**
- Contraceptive pill: synthetic oestrogen and progesterone -> **negative feedback** on the anterior pituitary -> less **FSH** (no follicle develops) and no **LH surge** (no ovulation).
- Action potential graph: give mV values and times, and name the ion and channel for each phase.
- Muscle: Ca²⁺ -> troponin -> tropomyosin moves -> binding sites exposed -> cross-bridges -> power stroke -> ATP detaches.`,
  questions: [
    {
      id: "a-biology-15-1", part: "15.1", paper: "P4", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain why impulses travel faster along myelinated neurones than along non-myelinated neurones of the same diameter.",
      scheme: [
        "1 mark: myelin (Schwann cells) is an electrical insulator / prevents ion movement across the membrane",
        "1 mark: depolarisation / action potentials only occur at nodes of Ranvier",
        "1 mark: local circuits form between nodes / impulse jumps from node to node (saltatory conduction)",
        "1 mark: fewer action potentials needed along the axon, so faster",
        "Max 3",
      ],
      model: `- The **myelin sheath** (Schwann cells) is an **electrical insulator**, so ions cannot move across the membrane where it is present.
- **Depolarisation** can only happen at the **nodes of Ranvier**, so **local circuits** form between nodes and the impulse jumps from node to node (**saltatory conduction**).
- Fewer action potentials are needed along the axon, so the impulse travels **much faster**.`,
    },
    {
      id: "a-biology-15-2", part: "15.1", paper: "P4", cmd: "Explain", marks: 5,
      stem: "A recording from an axon shows: resting potential -70 mV; at 0.5 ms the potential begins to rise rapidly, reaching +35 mV at 1.0 ms; it then falls, reaching -80 mV at 2.0 ms, and returns to -70 mV by 3.0 ms.",
      q: "Explain the changes in potential difference between 0.5 ms and 3.0 ms.",
      scheme: [
        "1 mark: 0.5 to 1.0 ms: threshold reached, voltage-gated Na⁺ channels open",
        "1 mark: Na⁺ diffuse in (down electrochemical gradient), depolarisation to +35 mV",
        "1 mark: 1.0 to 2.0 ms: Na⁺ channels close, voltage-gated K⁺ channels open",
        "1 mark: K⁺ diffuse out, repolarisation",
        "1 mark: -80 mV / hyperpolarisation because K⁺ channels are slow to close / too many K⁺ leave",
        "1 mark: 2.0 to 3.0 ms: K⁺ channels close, Na⁺/K⁺ pump (3 Na⁺ out, 2 K⁺ in) and leak channels restore -70 mV",
        "Max 5",
      ],
      model: `- **0.5 to 1.0 ms (depolarisation)**: the membrane reaches **threshold**, **voltage-gated Na⁺ channels** open and **Na⁺ diffuses in**, so the inside becomes positive, reaching **+35 mV**.
- **1.0 to 2.0 ms (repolarisation)**: Na⁺ channels **close** and **voltage-gated K⁺ channels open**; **K⁺ diffuses out**, so the potential falls.
- **-80 mV at 2.0 ms (hyperpolarisation)**: the K⁺ channels are **slow to close**, so slightly too much K⁺ leaves.
- **2.0 to 3.0 ms**: the K⁺ channels close and the **Na⁺/K⁺ pump** (3 Na⁺ out, 2 K⁺ in) with leak channels restores the **resting potential of -70 mV**.`,
    },
    {
      id: "a-biology-15-3", part: "15.1", paper: "P4", cmd: "Explain", marks: 4,
      stem: null,
      q: "The combined oral contraceptive pill contains synthetic forms of oestrogen and progesterone. Explain how it prevents pregnancy.",
      scheme: [
        "1 mark: high levels of oestrogen and progesterone (in the blood) inhibit the anterior pituitary / hypothalamus by negative feedback",
        "1 mark: less FSH secreted, so follicles do not develop / mature",
        "1 mark: no LH surge",
        "1 mark: so no ovulation / no egg released",
        "1 mark: progesterone thickens cervical mucus, so sperm cannot pass easily",
        "Max 4",
      ],
      model: `- The steady, high levels of synthetic **oestrogen and progesterone** act by **negative feedback** on the **anterior pituitary** (and hypothalamus).
- Less **FSH** is secreted, so **no follicle develops** in the ovary.
- There is **no LH surge**, so **ovulation does not happen**: no egg is released to be fertilised.
- The progesterone also **thickens the cervical mucus**, making it harder for sperm to pass.`,
    },
    {
      id: "a-biology-15-4", part: "15.1", paper: "P4", cmd: "Describe", marks: 8,
      stem: null,
      q: "Describe the sequence of events from the arrival of an action potential at a neuromuscular junction to the shortening of a sarcomere.",
      scheme: [
        "1 mark: action potential arrives at presynaptic membrane, voltage-gated Ca²⁺ channels open, Ca²⁺ enters",
        "1 mark: vesicles fuse with presynaptic membrane, releasing acetylcholine by exocytosis",
        "1 mark: ACh diffuses across the cleft and binds to receptors on the sarcolemma (motor end plate)",
        "1 mark: Na⁺ channels open, sarcolemma depolarised, action potential spreads along it and down T-tubules",
        "1 mark: sarcoplasmic reticulum releases Ca²⁺",
        "1 mark: Ca²⁺ binds to troponin, which changes shape and moves tropomyosin",
        "1 mark: myosin-binding sites on actin exposed",
        "1 mark: myosin heads bind to actin, forming cross-bridges",
        "1 mark: myosin heads tilt / power stroke, pulling actin filaments towards the centre (M line) of the sarcomere",
        "1 mark: ATP binds to myosin head, causing it to detach; ATP hydrolysis re-cocks the head (cycle repeats)",
        "1 mark: acetylcholinesterase breaks down ACh so the muscle is not continuously stimulated",
        "Max 8",
      ],
      model: `**At the neuromuscular junction**
1. The action potential opens **voltage-gated Ca²⁺ channels**; Ca²⁺ enters the presynaptic knob.
2. Vesicles release **acetylcholine** by **exocytosis**; it diffuses across the cleft and binds to **receptors** on the **sarcolemma**.
3. Na⁺ channels open, the sarcolemma **depolarises** and the action potential spreads along it and down the **T-tubules**. **Acetylcholinesterase** then breaks ACh down.

**In the muscle fibre (sliding filament model)**
4. The **sarcoplasmic reticulum** releases **Ca²⁺**.
5. Ca²⁺ binds to **troponin**, which changes shape and pulls **tropomyosin** away from the **binding sites on actin**.
6. **Myosin heads** bind to actin, forming **cross-bridges**, then tilt (**power stroke**), pulling the actin towards the centre of the sarcomere.
7. **ATP** binds to the myosin head so it **detaches**; ATP hydrolysis **re-cocks** the head, ready to bind further along.
8. Repeated cycles slide actin over myosin, so the **sarcomere shortens** (I band and H zone get shorter).`,
    },
    {
      id: "a-biology-15-5", part: "15.2", paper: "P4", cmd: "Explain", marks: 4,
      stem: null,
      q: "Explain how auxin causes cells in a shoot to elongate.",
      scheme: [
        "1 mark: auxin binds to receptors on the cell surface membrane / stimulates proton pumps",
        "1 mark: H⁺ actively pumped (using ATP) into the cell wall, lowering the pH",
        "1 mark: low pH activates expansins (proteins) in the cell wall",
        "1 mark: expansins loosen the bonds between cellulose microfibrils, so the wall becomes more extensible",
        "1 mark: cell takes up water by osmosis and elongates",
        "Max 4",
      ],
      model: `This is the **acid growth hypothesis**:
1. Auxin binds to **receptors** and stimulates **proton pumps** in the cell surface membrane, which use ATP to pump **H⁺ into the cell wall**.
2. The **low pH** activates **expansins**, which loosen the links between **cellulose microfibrils**.
3. The wall becomes **more stretchable**, so the cell takes in water by **osmosis** and **elongates**.`,
    },
  ],
  games: [
    { name: "Ion Gate Rhythm", idea: "A rhythm game where students open Na⁺ and K⁺ gates in time with a moving voltage line to fire perfect action potentials.", how: "Notes scroll for depolarisation, repolarisation and the pump; opening a gate too early or late distorts the trace; a myelin mode makes players hit only the nodes, so they feel saltatory conduction speed up the song.", teaches: "15.1" },
    { name: "Cross-Bridge Crew", idea: "Players control a crew of myosin heads pulling an actin rope, with Ca²⁺ and ATP as limited resources.", how: "They must release Ca²⁺ to uncover binding sites, then bind, pull and spend ATP to detach in sequence; running out of ATP causes rigor (heads stuck), showing why ATP is needed to release, not to bind.", teaches: "15.1" },
  ],
};

A.chapters["16"] = {
  gaps: "The notes miss the full layout examiners expect for genetic diagrams, how to spot linkage from a test-cross result, and how to word a chi-squared conclusion.",
  quick: `**Must-know definitions**
- **Allele**: a different form of the same gene, at the same **locus**.
- **Homologous chromosomes**: a pair with the same genes at the same loci (one maternal, one paternal), which may carry different alleles.
- **Test cross**: crossing an individual showing the dominant phenotype with a homozygous recessive, to find its genotype.
- **Autosomal linkage**: genes on the same (non-sex) chromosome tend to be inherited together; only **crossing over** separates them.

**Common mistakes**
- Missing steps in a genetic diagram. Examiners want: parental **phenotypes**, parental **genotypes**, **gametes** (circled), offspring **genotypes** (Punnett square), offspring **phenotypes** and **ratio**.
- Writing sex-linked genotypes without X and Y (write **XᴴXʰ**, **XʰY**).
- Saying chi-squared "proves" a hypothesis. It shows whether a difference is **significant** or **due to chance**.

**Exam technique**
- Linkage clue: a dihybrid **test cross** expected to give 1 : 1 : 1 : 1 gives mostly **two parental classes** and a few **recombinants**.
- Epistasis clue: a dihybrid F2 gives **three** phenotypes, e.g. **9 : 3 : 4** (recessive epistasis) or **12 : 3 : 1** (dominant epistasis).
- χ² conclusion: compare with the critical value at **p = 0.05** and the right degrees of freedom (classes - 1), then say in words whether the difference between observed and expected is significant.`,
  questions: [
    {
      id: "a-biology-16-1", part: "16.1", paper: "P4", cmd: "Explain", marks: 3,
      stem: null,
      q: "Explain how independent assortment during meiosis produces genetic variation.",
      scheme: [
        "1 mark: at metaphase I homologous pairs line up on the equator in random orientation",
        "1 mark: which chromosome of each pair goes to which pole is independent of the other pairs",
        "1 mark: so gametes get different combinations of maternal and paternal chromosomes / alleles (2ⁿ combinations, about 8 million in humans)",
        "1 mark: also random orientation of chromatids (different after crossing over) at metaphase II",
        "Max 3",
      ],
      model: `- At **metaphase I**, **homologous pairs** line up on the equator in a **random orientation**.
- Which chromosome of each pair goes to each pole is **independent** of every other pair.
- So each gamete gets a **different combination of maternal and paternal chromosomes** and therefore alleles (2²³, about 8 million, combinations in humans).`,
    },
    {
      id: "a-biology-16-2", part: "16.2", paper: "P4", cmd: "Explain", marks: 4,
      stem: "Haemophilia A is caused by a recessive allele of the F8 gene on the X chromosome. A woman who is a carrier and a man without haemophilia plan to have children.",
      q: "Using a genetic diagram, calculate the probability that their next child will be a boy with haemophilia.",
      scheme: [
        "1 mark: parental genotypes XᴴXʰ and XᴴY",
        "1 mark: gametes Xᴴ, Xʰ and Xᴴ, Y",
        "1 mark: offspring genotypes XᴴXᴴ, XᴴXʰ, XᴴY, XʰY with phenotypes",
        "1 mark: probability = 0.25 / 1 in 4 / 25%",
      ],
      model: `Parental phenotypes: carrier female x unaffected male
Parental genotypes: **XᴴXʰ** x **XᴴY**
Gametes: (Xᴴ) (Xʰ) and (Xᴴ) (Y)

| | Xᴴ | Y |
|---|---|---|
| **Xᴴ** | XᴴXᴴ unaffected female | XᴴY unaffected male |
| **Xʰ** | XᴴXʰ carrier female | **XʰY haemophiliac male** |

Probability of a boy with haemophilia = 1 out of 4 = **0.25**.`,
    },
    {
      id: "a-biology-16-3", part: "16.2", paper: "P4", cmd: "Calculate", marks: 5,
      stem: "A farmer near Rose-Belle crossed two tomato plants heterozygous for two unlinked genes (tall/dwarf and red/yellow fruit). Expected ratio 9 : 3 : 3 : 1. Observed offspring (total 320): tall red 172, tall yellow 66, dwarf red 61, dwarf yellow 21. Critical value of χ² for 3 degrees of freedom at p = 0.05 is 7.82.",
      q: "(a) Calculate χ² for these results. Show your working. [3]\n(b) What does your value show? Explain your answer. [2]",
      scheme: [
        "(a) 1 mark: expected values 180, 60, 60, 20",
        "(a) 1 mark: (O-E)²/E values 0.36, 0.60, 0.02, 0.05 (allow rounding)",
        "(a) 1 mark: χ² = 1.02 (allow 1.0 to 1.03)",
        "(b) 1 mark: 1.02 is less than the critical value 7.82 (at 3 degrees of freedom, p = 0.05)",
        "(b) 1 mark: the difference between observed and expected is not significant / due to chance, so the results fit a 9 : 3 : 3 : 1 ratio (accept the null hypothesis)",
      ],
      model: `(a) Expected: 320 x 9/16 = **180**, 320 x 3/16 = **60**, **60**, 320 x 1/16 = **20**.

| Class | O | E | (O - E)² / E |
|---|---|---|---|
| tall red | 172 | 180 | 64 / 180 = 0.36 |
| tall yellow | 66 | 60 | 36 / 60 = 0.60 |
| dwarf red | 61 | 60 | 1 / 60 = 0.02 |
| dwarf yellow | 21 | 20 | 1 / 20 = 0.05 |

χ² = **1.02**

(b) 1.02 is **less than the critical value of 7.82** (3 degrees of freedom, p = 0.05), so the difference between observed and expected results is **not significant** and is **due to chance**. The results support a **9 : 3 : 3 : 1** ratio for two unlinked genes.`,
    },
    {
      id: "a-biology-16-4", part: "16.3", paper: "P4", cmd: "Explain", marks: 7,
      stem: "The bacterium Escherichia coli only makes β-galactosidase and lactose permease when lactose is present and glucose is absent.",
      q: "Explain how the lac operon controls the production of these enzymes, and why this is an advantage to the bacterium.",
      scheme: [
        "1 mark: structural genes lacZ (beta-galactosidase) and lacY (permease) are transcribed together from one promoter",
        "1 mark: regulatory gene codes for a repressor protein (always made)",
        "1 mark: no lactose: repressor binds to the operator",
        "1 mark: so RNA polymerase cannot bind to the promoter / move along, no transcription of the structural genes",
        "1 mark: lactose present: lactose binds to the repressor, changing its shape",
        "1 mark: repressor can no longer bind / leaves the operator",
        "1 mark: RNA polymerase binds to the promoter and transcribes the structural genes; mRNA translated into the enzymes",
        "1 mark: inducible system",
        "1 mark: advantage: enzymes only made when needed, saving energy / ATP / amino acids",
        "Max 7, advantage point needed for full marks",
      ],
      model: `**Parts of the operon**: a **promoter**, an **operator**, and the **structural genes** lacZ (β-galactosidase) and lacY (permease). A separate **regulatory gene** codes for a **repressor protein**.

**Lactose absent**
1. The repressor binds to the **operator**.
2. **RNA polymerase** cannot bind to the promoter and transcribe the structural genes, so **no enzymes** are made.

**Lactose present**
3. Lactose binds to the repressor and **changes its shape**, so it **can no longer bind** to the operator.
4. RNA polymerase **transcribes** lacZ and lacY; the mRNA is **translated** into the enzymes, so lactose can be taken up and hydrolysed. (This is an **inducible** system.)

**Advantage**: the enzymes are only made **when lactose is available**, so the bacterium does not waste **ATP and amino acids** making proteins it cannot use.`,
    },
  ],
  games: [
    { name: "Meiosis Card Shuffle", idea: "Each student holds paired chromosome cards with alleles; crossing over swaps card segments and lining up decides which go to each gamete.", how: "Students physically or digitally deal chromosome pairs at metaphase I, swap segments at chiasmata, then count how many different gametes the class made; the game reveals the 2ⁿ rule as n grows.", teaches: "16.1" },
    { name: "Operon Switchboard", idea: "A control panel for the lac operon with switches for lactose, glucose and mutant repressors.", how: "Students predict whether β-galactosidase is made in each scenario (including a repressor that cannot bind lactose, or a mutated operator) before flipping switches; the panel shows RNA polymerase moving or blocked.", teaches: "16.3" },
  ],
};

A.chapters["17"] = {
  gaps: "The notes miss a worked Hardy-Weinberg calculation, heterozygote advantage (sickle cell and malaria) as a real example of selection, and how to write a t-test conclusion.",
  quick: `**Must-know definitions**
- **Selection pressure**: an environmental factor (predation, disease, competition) that changes which individuals survive and reproduce.
- **Allele frequency**: the proportion of all copies of a gene in a population that are one particular allele.
- **Genetic drift**: random change in allele frequency, strongest in small populations.
- **Speciation**: formation of a new species when populations become **reproductively isolated** and can no longer interbreed to produce fertile offspring.

**Common mistakes**
- Saying organisms "adapt" or "mutate to survive". Mutations are **random**; individuals with an advantageous allele are more likely to **survive and reproduce**, passing it on.
- In Hardy-Weinberg, using the percentage of affected people as q instead of **q²**.
- Saying the t-test shows a difference is "proved". Say whether the difference between the means is **significant at p = 0.05**.

**Exam technique**
- Hardy-Weinberg: start from **q²** (homozygous recessive), take the square root for q, then p = 1 - q, carriers = **2pq**.
- t-test: degrees of freedom = n₁ + n₂ - 2. If t > critical value, the difference is significant (reject the null hypothesis).
- Natural selection answers: variation -> selection pressure -> survive and reproduce -> pass on alleles -> allele frequency changes over generations.
- Heterozygote advantage: HbA HbS carriers resist malaria better than HbA HbA and do not get sickle cell anaemia like HbS HbS, so both alleles stay in the population where malaria is common.`,
  questions: [
    {
      id: "a-biology-17-1", part: "17.2", paper: "P4", cmd: "Calculate", marks: 3,
      stem: "In a population, 1 in every 2500 babies is born with cystic fibrosis, a recessive condition.",
      q: "Use the Hardy-Weinberg equations to calculate the percentage of the population who are carriers. Show your working.",
      scheme: [
        "1 mark: q² = 1/2500 = 0.0004, so q = 0.02",
        "1 mark: p = 1 - 0.02 = 0.98",
        "1 mark: 2pq = 2 x 0.98 x 0.02 = 0.0392, so 3.92% (allow 3.9% or 4%)",
      ],
      model: `- Homozygous recessive frequency q² = 1 / 2500 = **0.0004**, so q = √0.0004 = **0.02**
- p = 1 - q = **0.98**
- Carriers = 2pq = 2 x 0.98 x 0.02 = 0.0392 = **3.9%**`,
    },
    {
      id: "a-biology-17-2", part: "17.1", paper: "P4", cmd: "Explain", marks: 4,
      stem: "Shell length of a sea snail was measured on a sheltered beach and an exposed rocky shore on the east coast of Mauritius, 10 snails at each site. A t-test gave t = 3.1. The critical value at p = 0.05 for 18 degrees of freedom is 2.10.",
      q: "(a) Explain why a t-test is a suitable test for these data. [2]\n(b) State what the result shows. Explain your answer. [2]",
      scheme: [
        "(a) 1 mark: comparing the means of two samples / two groups",
        "(a) 1 mark: continuous data (shell length) that are (approximately) normally distributed",
        "(b) 1 mark: t (3.1) is greater than the critical value (2.10)",
        "(b) 1 mark: so there is a significant difference between the mean shell lengths (reject the null hypothesis); the difference is unlikely to be due to chance",
      ],
      model: `(a) A t-test compares the **means of two samples**, and shell length is **continuous** data that is likely to be **normally distributed**.

(b) t = **3.1** is **greater than the critical value of 2.10** (18 degrees of freedom, p = 0.05), so the difference in mean shell length between the two beaches is **significant** and **unlikely to be due to chance**; the null hypothesis is rejected.`,
    },
    {
      id: "a-biology-17-3", part: "17.2", paper: "P4", cmd: "Explain", marks: 5,
      stem: null,
      q: "Explain why the sickle cell allele (HbS) is more common in populations living where malaria is common than in other populations.",
      scheme: [
        "1 mark: HbS HbS individuals have sickle cell anaemia and are less likely to survive to reproduce",
        "1 mark: HbA HbA individuals are more likely to die from / be seriously ill with malaria",
        "1 mark: HbA HbS (heterozygotes) have (some) resistance to malaria and do not have sickle cell anaemia (only mild symptoms)",
        "1 mark: so heterozygotes are more likely to survive and reproduce: heterozygote advantage",
        "1 mark: both alleles passed on, so HbS stays at a relatively high frequency (balanced polymorphism)",
        "1 mark: where there is no malaria, HbS gives no advantage and is selected against, so it is rare",
        "Max 5",
      ],
      model: `- People with **HbS HbS** have **sickle cell anaemia** and are less likely to survive and reproduce, so selection acts **against** HbS.
- People with **HbA HbA** are more likely to **die from malaria**, so selection also acts **against** HbA where malaria is common.
- **Heterozygotes (HbA HbS)** have some **resistance to malaria** and do not have sickle cell anaemia, so they are the most likely to **survive and reproduce**: this is **heterozygote advantage**.
- Heterozygotes pass on **both alleles**, so HbS stays at a **relatively high frequency**.
- Where there is no malaria, HbS gives no advantage and is selected against, so it is **rare**.`,
    },
    {
      id: "a-biology-17-4", part: "17.3", paper: "P4", cmd: "Explain", marks: 6,
      stem: "Imagine that a population of lizards lives on a large island. A storm carries a few lizards to a distant smaller island, where the main food is hard seeds rather than insects.",
      q: "Explain how a new species of lizard could form on the smaller island.",
      scheme: [
        "1 mark: the two populations are geographically isolated (sea is a barrier), so no gene flow / interbreeding",
        "1 mark: founder effect: the few lizards carry only some of the alleles / different allele frequencies",
        "1 mark: (random) mutations occur in each population",
        "1 mark: different selection pressures (hard seeds), e.g. lizards with stronger jaws / larger heads survive and reproduce",
        "1 mark: they pass on these alleles, so allele frequencies change over many generations (directional selection)",
        "1 mark: genetic drift has a large effect in the small population",
        "1 mark: eventually the populations are reproductively isolated: they can no longer interbreed to produce fertile offspring = new species (allopatric speciation)",
        "Max 6",
      ],
      model: `This would be **allopatric speciation**:
1. The sea is a **geographical barrier**, so there is **no gene flow** between the two populations.
2. The few lizards that arrive carry only **some of the alleles** of the original population (**founder effect**), and **genetic drift** has a big effect in a small population.
3. **Random mutations** arise separately in each population.
4. On the small island the **selection pressure** is different: lizards with, for example, **stronger jaws** can crack hard seeds, so they **survive and reproduce** more and pass on their alleles.
5. Over **many generations** the **allele frequencies** of the two populations become very different.
6. Eventually they are **reproductively isolated**: even if they met, they could **no longer interbreed to produce fertile offspring**, so they are separate species.`,
    },
  ],
  games: [
    { name: "Allele Jar Islands", idea: "Coloured beads in jars represent allele pools; students draw founders, apply selection and watch frequencies drift on two islands.", how: "Each round they draw beads to form the next generation, remove beads under a selection card (predator, seed type), and graph p and q; after many rounds they test whether the islands' populations could still interbreed.", teaches: "17.2, 17.3" },
    { name: "Hardy-Weinberg Census", idea: "A village of virtual people with visible phenotypes and hidden genotypes; students must estimate how many carriers live there.", how: "They count the recessive phenotype, compute q², q, p and 2pq, then 'test' a random sample to check; later rounds break an assumption (migration, selection) and players explain why the prediction fails.", teaches: "17.1, 17.2" },
  ],
};

A.chapters["18"] = {
  gaps: "The notes say 'know the key features' of the four eukaryotic kingdoms without listing them, and miss a worked Simpson's index and how to choose and word Pearson vs Spearman.",
  quick: `**Must-know definitions**
- **Niche**: the role of a species in its ecosystem, including what it feeds on, where it lives and how it interacts with other organisms.
- **Species richness**: the number of different species; **species evenness**: how equal their numbers are. Simpson's index uses both.
- **Kingdom features**: **Protoctista** (eukaryotic, mostly single-celled, very varied); **Fungi** (chitin walls, heterotrophic by absorbing food, hyphae, no chlorophyll, store glycogen); **Plantae** (multicellular, cellulose walls, chloroplasts, autotrophic, store starch); **Animalia** (multicellular, no cell walls, heterotrophic, nervous coordination, store glycogen).

**Common mistakes**
- Forgetting the "1 -" in Simpson's index (D = 1 - Σ(n/N)²), which flips the meaning.
- Saying a strong correlation proves cause. It shows an **association** only.
- Placing quadrats where it "looks interesting". Use **random coordinates** (random number generator on a grid).
- Calling viruses prokaryotes. They are **not cells** and are outside the three domains.

**Exam technique**
- Spearman's rank: rₛ = 1 - (6Σd²) ÷ (n³ - n). Use it for ranked or non-normal data; Pearson for normally distributed data with a linear trend.
- Compare r or rₛ with the critical value at p = 0.05: if larger, the correlation is significant.
- Mark-release-recapture: N = (n₁ x n₂) ÷ m₂; always state one assumption.
- Conservation: give a method and **how it helps** (e.g. seed banks keep genetic diversity for reintroduction).`,
  questions: [
    {
      id: "a-biology-18-1", part: "18.1", paper: "P4", cmd: "State", marks: 3,
      stem: null,
      q: "State three differences between organisms in the domain Archaea and organisms in the domain Bacteria.",
      scheme: [
        "1 mark each, max 3:",
        "Bacteria have peptidoglycan in the cell wall; Archaea do not",
        "Archaea membrane lipids are ether-linked / branched; Bacteria are ester-linked / unbranched",
        "ribosomal proteins / rRNA differ (Archaea more similar to Eukarya)",
        "Archaea often live in extreme environments (accept as 1 mark only if no other differences given)",
      ],
      model: `1. **Bacteria** have **peptidoglycan** in their cell walls, whereas **Archaea** do not.
2. Archaea have **ether-linked, branched** membrane lipids, whereas Bacteria have **ester-linked** lipids.
3. Archaea have **different ribosomal proteins and rRNA**, more similar to those of Eukarya.`,
    },
    {
      id: "a-biology-18-2", part: "18.2", paper: "P4", cmd: "Calculate", marks: 4,
      stem: "Students sampled plants in quadrats at two coastal sites. Site A (protected): species W 20, X 10, Y 6, Z 4 individuals. Site B (near a hotel development) had a Simpson's index of diversity D = 0.31. D = 1 - Σ(n/N)².",
      q: "(a) Calculate D for site A. Show your working. [3]\n(b) Compare the diversity of the two sites. [1]",
      scheme: [
        "(a) 1 mark: N = 40",
        "(a) 1 mark: Σ(n/N)² = 0.25 + 0.0625 + 0.0225 + 0.01 = 0.345",
        "(a) 1 mark: D = 1 - 0.345 = 0.655 / 0.66",
        "(b) 1 mark: site A is more diverse (0.66 compared with 0.31); site B is dominated by fewer species / less even",
      ],
      model: `(a) N = 20 + 10 + 6 + 4 = **40**
Σ(n/N)² = (20/40)² + (10/40)² + (6/40)² + (4/40)² = 0.25 + 0.0625 + 0.0225 + 0.01 = **0.345**
D = 1 - 0.345 = **0.66**

(b) Site A has **higher diversity** (0.66 compared with 0.31): its species are present in more even numbers, so site B is more dominated by a few species.`,
    },
    {
      id: "a-biology-18-3", part: "18.2", paper: "P4", cmd: "Calculate", marks: 3,
      stem: "To estimate the number of ground beetles in a field, 60 beetles were caught, marked and released. One day later, 50 beetles were caught, of which 12 were marked.",
      q: "(a) Estimate the population size. [2]\n(b) State one assumption made in this method. [1]",
      scheme: [
        "(a) 1 mark: N = (60 x 50) / 12",
        "(a) 1 mark: 250",
        "(b) 1 mark: any one: marks do not affect survival / make beetles easier to see by predators; marks do not rub off; marked beetles mix randomly with the population; no births, deaths or migration between samples (closed population)",
      ],
      model: `(a) N = (n₁ x n₂) / m₂ = (60 x 50) / 12 = **250 beetles**

(b) The marked beetles **mix randomly** back into the population before the second sample (and the marks do not rub off or affect survival).`,
    },
    {
      id: "a-biology-18-4", part: "18.3", paper: "P4", cmd: "Explain", marks: 7,
      stem: "An endemic bird on an island such as Mauritius is endangered because its forest habitat has been cleared and introduced rats and monkeys eat its eggs.",
      q: "Explain how different conservation methods could be used to increase the population of this bird.",
      scheme: [
        "1 mark: protect remaining forest as a national park / nature reserve, so habitat and food sources are not lost",
        "1 mark: restore habitat by replanting native trees / removing invasive plants",
        "1 mark: control or remove invasive predators (rats, monkeys) by trapping / culling / predator-free islets, so more eggs survive",
        "1 mark: captive breeding in zoos / breeding centres to increase numbers",
        "1 mark: keep records / studbooks to avoid inbreeding and maintain genetic diversity",
        "1 mark: reintroduce captive-bred birds into protected habitat",
        "1 mark: frozen zoo / store gametes or embryos; assisted reproduction (IVF not usual for birds, accept artificial insemination)",
        "1 mark: supplementary feeding / nest boxes protected from predators",
        "1 mark: education and involving local communities; legal protection (e.g. CITES controls trade, IUCN Red List status raises awareness)",
        "Max 7",
      ],
      model: `Tackle each cause of decline, then boost numbers:

**Protect and restore the habitat**
- Make the remaining forest a **national park or reserve**, so it cannot be cleared.
- **Replant native trees** and remove invasive plants, so the bird has food and nest sites.

**Remove the threat**
- **Trap or cull invasive predators** (rats, monkeys), or move birds to **predator-free islets**, so more eggs and chicks survive.

**Increase numbers**
- **Captive breeding** in a breeding centre or zoo, keeping **breeding records** to avoid **inbreeding** and keep **genetic diversity**.
- **Reintroduce** captive-bred birds into the protected, predator-controlled habitat, and support them with **nest boxes** and **supplementary feeding**.
- Store **sperm or embryos** (a frozen zoo) as insurance.

**Support**: legal protection, **IUCN Red List** listing to raise awareness, and **education** of local people so the habitat is valued.`,
    },
  ],
  games: [
    { name: "Quadrat Drop", idea: "An aerial photo of an invented coastal habitat where students throw virtual quadrats using random coordinates.", how: "Players generate random coordinates, count species in each quadrat, then calculate Simpson's index; a second site with a hidden development lets them compare and see how non-random placement biases the result.", teaches: "18.2" },
    { name: "Rescue the Endemic", idea: "A strategy game managing an endangered island bird with a budget for habitat, predator control, captive breeding and reintroduction.", how: "Each year players allocate funds; random events (cyclone, disease, low genetic diversity from inbreeding) test their plan; they must justify each choice using the syllabus methods.", teaches: "18.3" },
  ],
};

A.chapters["19"] = {
  gaps: "The notes miss why the same restriction enzyme cuts the gene and the plasmid, why bacteria need intron-free cDNA, and the practical steps and controls in gel electrophoresis.",
  quick: `**Must-know definitions**
- **Recombinant DNA**: DNA made by joining DNA from two different sources (e.g. a human gene in a bacterial plasmid).
- **Vector**: something that carries DNA into a cell (plasmid, virus, liposome).
- **Primer**: a short single strand of DNA complementary to the start of the target sequence, so DNA polymerase can begin copying.
- **Genetic screening**: testing a person's DNA for the presence of particular alleles (e.g. BRCA1/BRCA2, Huntington's).

**Common mistakes**
- Using different restriction enzymes for gene and plasmid. The **same** enzyme gives **complementary sticky ends**.
- Saying reverse transcriptase is used because bacteria cannot read human DNA. It is used because bacteria **cannot remove introns**; mRNA gives **cDNA with no introns**.
- Saying DNA moves to the negative electrode. DNA is **negatively charged** (phosphate groups), so it moves to the **positive** electrode.
- Saying Taq polymerase is used because it is "fast". It is **thermostable**: it is not denatured at 95 °C.

**Exam technique**
- Electrophoresis method: load samples into **wells** at the negative end, run in **buffer**, use a **DNA ladder** of known sizes, then **stain** (or use a fluorescent tag) to see bands.
- Discuss / evaluate GM questions: give benefits **and** concerns, each explained, then a reasoned conclusion.
- Gene therapy: name the vector and the target cells, and give a problem (short-lived effect, immune response, insertion in the wrong place).`,
  questions: [
    {
      id: "a-biology-19-1", part: "19.1", paper: "P4", cmd: "Explain", marks: 3,
      stem: null,
      q: "When making human insulin in bacteria, the gene is usually made from mRNA using reverse transcriptase. Explain why.",
      scheme: [
        "1 mark: human genes contain introns",
        "1 mark: bacteria cannot remove introns / splice pre-mRNA",
        "1 mark: mRNA has had introns removed, so cDNA made from it has no introns (and can be translated correctly)",
        "1 mark: beta cells contain many copies of insulin mRNA, easier to find than the single gene",
        "Max 3",
      ],
      model: `- Human genes contain **introns**, but **bacteria cannot remove introns** (no splicing), so they could not make the right protein from the human gene.
- Mature **mRNA** has already had the introns removed, so **reverse transcriptase** makes **cDNA** with **no introns**, which the bacteria can transcribe and translate correctly.
- Insulin-making β cells contain **many copies of insulin mRNA**, so it is easier to obtain than the single copy of the gene.`,
    },
    {
      id: "a-biology-19-2", part: "19.1", paper: "P4", cmd: "Explain", marks: 5,
      stem: "A goat breeder in Rodrigues wants to know which of two males, M1 or M2, is the father of a kid. DNA from the mother, the kid, M1 and M2 was amplified by PCR, cut with a restriction enzyme and separated by gel electrophoresis. The kid has 6 bands: 3 match bands of the mother; the other 3 all match bands of M2. M1 shares only 1 band with the kid.",
      q: "(a) Explain how gel electrophoresis separates the DNA fragments. [3]\n(b) State which male is the father and explain your answer. [2]",
      scheme: [
        "(a) 1 mark: DNA is negatively charged (phosphate groups)",
        "(a) 1 mark: moves through the gel towards the positive electrode / anode",
        "(a) 1 mark: smaller fragments move faster / further through the gel (mesh) than larger fragments",
        "(a) 1 mark: so fragments separate by size / length",
        "(a) Max 3",
        "(b) 1 mark: M2",
        "(b) 1 mark: all the kid's bands not from the mother match M2; half of a kid's DNA comes from each parent (M1 shares only 1)",
      ],
      model: `(a)
- DNA is **negatively charged** because of its **phosphate groups**, so it moves through the gel towards the **positive electrode**.
- The gel acts as a mesh: **smaller fragments move faster and further** than larger ones.
- So the fragments are **separated by length**, forming bands.

(b) **M2**. A kid inherits **half its DNA from each parent**. The 3 bands not from the mother **all match M2**, whereas M1 matches only 1 of the kid's bands.`,
    },
    {
      id: "a-biology-19-3", part: "19.1", paper: "P4", cmd: "Describe", marks: 5,
      stem: null,
      q: "Describe how the polymerase chain reaction (PCR) is used to make many copies of a DNA sequence.",
      scheme: [
        "1 mark: mix DNA, primers, free DNA nucleotides, Taq polymerase and buffer",
        "1 mark: heat to about 95 °C to break hydrogen bonds / separate (denature) the strands",
        "1 mark: cool to about 55-65 °C so primers anneal (bind by complementary base pairing) to the ends of the target sequence",
        "1 mark: heat to about 72 °C; Taq polymerase adds nucleotides to the primers, building complementary strands",
        "1 mark: Taq polymerase is thermostable / not denatured at high temperatures",
        "1 mark: cycle repeated (25-30 times); amount of DNA doubles each cycle",
        "Max 5",
      ],
      model: `1. Mix the **DNA**, two **primers**, free **DNA nucleotides**, **Taq polymerase** and buffer in a tube in a thermal cycler.
2. **About 95 °C**: hydrogen bonds break and the strands **separate**.
3. **About 55-65 °C**: the **primers anneal** by complementary base pairing to the ends of the target sequence.
4. **About 72 °C**: **Taq polymerase** adds nucleotides to the primers, building **complementary strands**. Taq is **thermostable**, so it survives the 95 °C step.
5. The cycle is **repeated** many times, and the amount of the target DNA **doubles each cycle**.`,
    },
    {
      id: "a-biology-19-4", part: "19.2", paper: "P4", cmd: "Explain", marks: 4,
      stem: null,
      q: "Children with severe combined immunodeficiency (SCID) caused by a faulty ADA gene can be treated by gene therapy. Explain how this treatment works and suggest one problem with it.",
      scheme: [
        "1 mark: a functional / normal allele of the ADA gene is inserted into a vector (e.g. a virus)",
        "1 mark: the vector delivers the gene into the patient's (stem cells of) white blood cells / T cells, outside the body",
        "1 mark: cells returned to the patient; they make ADA (enzyme), so lymphocytes work normally",
        "Problem, 1 mark: effect may be temporary (cells die, repeated treatment needed) / immune response to vector / gene inserted in wrong place (could activate an oncogene, cancer) / expensive",
        "Max 4",
      ],
      model: `- A **normal allele of the ADA gene** is inserted into a **vector**, usually a modified **virus**.
- **White blood cells** (or the stem cells that make them) are taken from the child, infected with the vector so they gain the working gene, and **returned** to the body.
- These cells now make the **ADA enzyme**, so the child's **lymphocytes** can work normally.
- **Problem**: the gene may insert in the **wrong place** in the genome, which could disrupt another gene and cause **cancer**; or the effect is **temporary** because the treated cells die.`,
    },
    {
      id: "a-biology-19-5", part: "19.3", paper: "P4", cmd: "Discuss", marks: 8,
      stem: "A farming cooperative is deciding whether to grow insect-resistant (Bt) cotton, which makes a toxin that kills certain caterpillar pests.",
      q: "Discuss the benefits and the possible problems of growing Bt cotton.",
      scheme: [
        "Benefits, max 5:",
        "1 mark: Bt toxin kills caterpillar pests that eat the plant, so less crop damage",
        "1 mark: higher yields / more cotton per hectare / more income",
        "1 mark: fewer insecticide sprays needed, so lower costs and less exposure for farm workers",
        "1 mark: less harm to non-target insects than broad-spectrum sprays (toxin only affects insects that eat the plant)",
        "1 mark: less land needed for the same yield",
        "Problems, max 5:",
        "1 mark: pests may evolve resistance to Bt toxin (selection pressure), making the crop less effective",
        "1 mark: secondary pests not affected by Bt may increase, so spraying is still needed",
        "1 mark: possible harm to non-target species that feed on the crop / reduced biodiversity",
        "1 mark: GM seed is expensive and may have to be bought every year / dependence on seed companies",
        "1 mark: gene flow to wild relatives",
        "1 mark: conclusion / judgement weighing benefits against problems (e.g. refuges of non-Bt crops to slow resistance)",
        "Max 8, must include both sides for full marks",
      ],
      model: `**Benefits**
- The plant makes **Bt toxin**, which kills caterpillar pests that eat it, so there is **less crop damage** and **higher yields** and income.
- Farmers need **fewer insecticide sprays**, saving money and reducing workers' **exposure to chemicals**.
- The toxin only affects insects that **eat the crop**, so fewer **non-target insects** are harmed than with broad sprays.
- Higher yields mean **less land** is needed for the same amount of cotton.

**Problems**
- Bt cotton is a constant **selection pressure**, so pests may **evolve resistance** to the toxin.
- **Secondary pests** that are not affected by Bt may increase, so some spraying may still be needed.
- **GM seed is expensive** and may need to be bought each season, making small farmers **dependent on seed companies**.
- Possible harm to some **non-target species** and **reduced biodiversity**; the gene could **spread to wild relatives**.

**Conclusion**: Bt cotton can raise yields and cut spraying, but the benefits only last if resistance is managed, for example by planting **refuges** of non-Bt cotton, and if farmers can afford the seed. On balance it is worthwhile **with** these precautions.`,
    },
  ],
  games: [
    { name: "Gene Cloning Workshop", idea: "A drag-and-drop lab bench where students build a recombinant plasmid to make human insulin in bacteria.", how: "They choose mRNA or genomic DNA, pick restriction enzymes (must match), add a promoter and a fluorescent marker gene, then transform bacteria; mistakes (introns left in, mismatched sticky ends, no promoter) produce no insulin, and players must diagnose why.", teaches: "19.1, 19.2" },
    { name: "Gel Detective", idea: "Students run virtual electrophoresis gels to solve paternity, food fraud and wildlife trade cases.", how: "They load wells, choose run time and read bands against a DNA ladder; each case needs the right conclusion plus one sentence explaining how fragment size relates to distance moved.", teaches: "19.1, 19.3" },
  ],
};
