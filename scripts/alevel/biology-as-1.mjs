// Cambridge International AS & A Level Biology 9700 · AS topics 1–6.
// Questions: [prompt, options, correctIndex, explanation], correct answer first (shuffled at build time).

export default [
  { n: "1", t: "Cell structure",
    parts: ["1.1 The microscope in cell studies", "1.2 Cells as the basic units of living organisms"],
    q: [
      ["Magnification is calculated as…", ["Image size ÷ actual size", "Actual size ÷ image size", "Image size × actual size", "Resolution ÷ image size"], 0, "M = I / A. Convert both to the same unit first."],
      ["Resolution is…", ["The ability to distinguish two points close together as separate", "How many times larger the image appears compared with the real specimen", "The brightness and contrast of the image", "The thickness of the specimen on the slide"], 0, "Electron microscopes have far higher resolution because electrons have a shorter wavelength than light."],
      ["1 µm equals…", ["1000 nm", "100 nm", "10 nm", "1 000 000 nm"], 0, "mm → µm → nm: multiply by 1000 each step."],
      ["An eyepiece graticule must be calibrated using…", ["A stage micrometer", "A ruler held over the slide", "The objective lens markings", "A haemocytometer"], 0, "The stage micrometer has a known scale, so you can work out the value of one graticule division at each magnification."],
      ["Which organelle is the site of aerobic respiration?", ["Mitochondrion", "Golgi body", "Ribosome", "Lysosome"], 0, "Mitochondria make most of the cell's ATP."],
      ["Ribosomes in prokaryotes are…", ["70S", "80S", "Bound to rough ER", "Surrounded by a membrane"], 0, "Eukaryotic cytoplasm has 80S ribosomes; prokaryotes, mitochondria and chloroplasts have 70S."],
      ["Which structure is found in a typical prokaryotic cell?", ["A cell wall containing peptidoglycan", "A nucleus surrounded by a double nuclear envelope", "Mitochondria for aerobic respiration", "Golgi body"], 0, "Prokaryotes have no membrane-bound organelles; DNA is circular and free in the cytoplasm."],
      ["Viruses are described as non-cellular because they…", ["Have no cytoplasm, ribosomes or metabolism of their own", "Are too small to see with a light microscope, even at high power", "Contain RNA instead of DNA", "Always cause disease in their host"], 0, "A virus is nucleic acid inside a protein capsid, sometimes with an envelope."]],
    notes: [
`## Light vs electron microscopes
| | Light | Electron (TEM / SEM) |
|---|---|---|
| Uses | Light | Beam of electrons |
| Max resolution | ~200 nm | ~0.5 nm (TEM) |
| Max useful magnification | ~×1500 | ~×500 000 |
| Specimens | Living or dead, colour | Dead only, in a vacuum, black and white |

**Magnification** = how many times bigger the image is. **Resolution** = the smallest distance between two points that still look separate. More magnification without more resolution just gives a bigger blur.

## Calculations
**M = I ÷ A** (image ÷ actual). Convert units first: 1 mm = 1000 µm, 1 µm = 1000 nm.
With a **scale bar**: measure the bar in mm, convert to µm, divide by the length it represents → magnification.

## Graticule and stage micrometer
1. Line the eyepiece graticule up with the stage micrometer.
2. Count how many graticule divisions match a known micrometer length.
3. One division = known length ÷ divisions (e.g. 100 µm ÷ 40 = 2.5 µm).
4. Recalibrate for every objective lens.

## Drawing rules
Sharp pencil, clear continuous lines, no shading, label lines with a ruler that touch the structure, use most of the space, only draw what you can see.`,
`## Eukaryotic organelles
| Structure | Function |
|---|---|
| Nucleus (envelope, pores, nucleolus) | Holds DNA; nucleolus makes ribosomes |
| Rough ER | Ribosomes on surface; makes and transports proteins |
| Smooth ER | Makes lipids and steroids |
| Golgi body | Modifies and packages proteins into vesicles |
| Mitochondria | Aerobic respiration → ATP; own circular DNA and 70S ribosomes |
| Ribosomes (80S) | Protein synthesis |
| Lysosomes | Hydrolytic enzymes; break down old organelles |
| Centrioles | Organise the spindle (animal cells) |
| Microvilli / cilia | Increase surface area / move fluid along a surface |
| Chloroplasts (plants) | Photosynthesis; own DNA and 70S ribosomes |
| Cell wall, plasmodesmata, large vacuole with tonoplast | Plant cells only |

**ATP** is made in respiration and used for energy-requiring processes (active transport, muscle contraction, synthesis).

## Prokaryotes
1–5 µm, **peptidoglycan** cell wall, **circular DNA** free in the cytoplasm, **plasmids**, **70S ribosomes**, no membrane-bound organelles. Some have a capsule or flagellum.

## Viruses
Not cells: nucleic acid (DNA **or** RNA) in a protein **capsid**, sometimes a lipid **envelope**. They only replicate inside host cells.`]},

  { n: "2", t: "Biological molecules",
    parts: ["2.1 Testing for biological molecules", "2.2 Carbohydrates and lipids", "2.3 Proteins", "2.4 Water"],
    q: [
      ["A positive Benedict's test for reducing sugars gives…", ["A brick-red precipitate after heating", "A purple colour without heating", "A blue-black colour that appears immediately", "A white emulsion"], 0, "The colour runs blue → green → yellow → orange → brick-red as concentration increases (semi-quantitative)."],
      ["To test for a non-reducing sugar you first…", ["Boil with dilute acid, then neutralise, then do Benedict's test", "Add iodine solution and look for a blue-black colour", "Shake with ethanol, then pour into water", "Add biuret reagent and warm gently in a water bath"], 0, "Acid hydrolyses sucrose into reducing monosaccharides."],
      ["Glycosidic bonds are formed by…", ["Condensation reactions", "Hydrolysis reactions", "Hydrogen bonding", "Oxidation"], 0, "Condensation releases a water molecule; hydrolysis uses one to break the bond."],
      ["Cellulose is made of…", ["β-glucose joined by 1,4 glycosidic bonds", "α-glucose joined by 1,4 and 1,6 glycosidic bonds", "Amino acids joined by peptide bonds", "Fatty acids and glycerol"], 0, "Alternate β-glucose molecules are flipped, forming straight chains held together by hydrogen bonds into microfibrils."],
      ["A triglyceride consists of…", ["One glycerol and three fatty acids joined by ester bonds", "Three glucose molecules joined by glycosidic bonds", "Glycerol, two fatty acids and a phosphate group", "Amino acids joined by peptide bonds"], 0, "Phospholipids have one fatty acid replaced by a phosphate group."],
      ["The tertiary structure of a protein is held together by…", ["Hydrogen, ionic and disulfide bonds and hydrophobic interactions", "Peptide bonds between amino acids only", "Glycosidic bonds between the R groups of every amino acid", "Ester bonds"], 0, "Peptide bonds hold the primary structure; the other bonds fold it into a 3D shape."],
      ["Haemoglobin is an example of…", ["A globular protein with quaternary structure", "A fibrous structural protein made of three polypeptide chains", "A polysaccharide", "A lipid"], 0, "Four polypeptides (2α, 2β), each with a haem group containing iron."],
      ["Water's high specific heat capacity means it…", ["Resists rapid changes in temperature", "Evaporates very easily at body temperature", "Is a poor solvent for ions", "Is less dense as a liquid than as ice"], 0, "Hydrogen bonds absorb a lot of energy, so habitats and bodies stay thermally stable."]],
    notes: [
`## The food tests
| Test for | Method | Positive |
|---|---|---|
| Reducing sugars | Benedict's, heat in a water bath | Blue → green → yellow → orange → **brick-red** |
| Non-reducing sugars | Negative Benedict's first; boil with dilute HCl, neutralise with NaHCO₃, Benedict's again | Brick-red after hydrolysis |
| Starch | Iodine solution | Orange-brown → **blue-black** |
| Lipids | **Emulsion test**: dissolve in ethanol, pour into water | **White, cloudy** emulsion |
| Proteins | **Biuret** reagent | Blue → **purple/lilac** |

## Semi-quantitative Benedict's
Make standards of known concentration, compare the colour (or use a **colorimeter**, or filter and weigh the precipitate). Keep volume, temperature and heating time the same.`,
`## Carbohydrates
- **Monosaccharides**: glucose (α and β differ at carbon 1), fructose, galactose.
- **Disaccharides** by **condensation** → **glycosidic bond**: maltose (glucose + glucose), sucrose (glucose + fructose), lactose (glucose + galactose). **Hydrolysis** breaks them.
- **Polysaccharides**:

| | Monomer | Bonds | Shape | Role |
|---|---|---|---|---|
| Amylose | α-glucose | 1,4 | Helix, compact | Energy store (plants) |
| Amylopectin | α-glucose | 1,4 and 1,6 | Branched, fast release | Energy store (plants) |
| Glycogen | α-glucose | 1,4 and many 1,6 | Very branched | Energy store (animals) |
| Cellulose | β-glucose | 1,4 (alternate flipped) | Straight chains → microfibrils | Strong cell walls |

## Lipids
- **Triglyceride** = glycerol + 3 fatty acids by **ester bonds**. Energy store, insulation, buoyancy, protection. Insoluble, so doesn't affect water potential.
- **Saturated** = no C=C double bonds; **unsaturated** = one or more (kinks, liquid at room temperature).
- **Phospholipid**: one fatty acid replaced by phosphate → **hydrophilic head**, **hydrophobic tails** → forms bilayers.`,
`## Building proteins
- Amino acid: amine group, carboxyl group, R group. Joined by **peptide bonds** (condensation) → polypeptide.
- **Primary** = sequence of amino acids.
- **Secondary** = α-helix and β-pleated sheet, held by **hydrogen bonds**.
- **Tertiary** = overall 3D folding: hydrogen, **ionic** and **disulfide** bonds, **hydrophobic interactions**.
- **Quaternary** = more than one polypeptide (and sometimes a prosthetic group).

## Globular vs fibrous
| Globular | Fibrous |
|---|---|
| Round, soluble | Long, insoluble |
| Metabolic roles (enzymes, haemoglobin) | Structural (collagen, keratin) |

**Haemoglobin**: 2 α + 2 β chains, each with a **haem** group containing **Fe²⁺** that binds O₂. Hydrophilic R groups outside make it soluble.
**Collagen**: three polypeptides wound into a triple helix (every third amino acid is glycine), cross-linked into fibrils and fibres → huge tensile strength (tendons, skin, bone).`,
`## Water
Water is **polar** (δ− oxygen, δ+ hydrogens), so molecules form **hydrogen bonds**. That gives:
- **Solvent**: ions and polar molecules dissolve → transport in blood, xylem; reactions in cytoplasm.
- **High specific heat capacity**: temperature changes slowly → stable habitats and body temperature.
- **High latent heat of vaporisation**: evaporation (sweating, transpiration) removes a lot of heat → cooling.

> Exam tip: always link the property → the hydrogen bonds → why it matters to living things.`]},

  { n: "3", t: "Enzymes",
    parts: ["3.1 Mode of action of enzymes", "3.2 Factors that affect enzyme action"],
    q: [
      ["Enzymes speed up reactions by…", ["Lowering the activation energy", "Raising the temperature", "Increasing the energy of the products", "Being used up in the reaction"], 0, "Enzymes are biological catalysts: unchanged at the end."],
      ["The induced-fit hypothesis states that…", ["The active site changes shape slightly as the substrate binds", "The active site is rigid and fits the substrate exactly", "Enzymes change the shape of the products after they are released", "Substrates can bind anywhere on the enzyme"], 0, "Binding moulds the active site around the substrate, putting strain on bonds."],
      ["Above the optimum temperature, rate falls because…", ["Bonds holding the tertiary structure break and the active site changes shape", "Molecules move more slowly and collide less often", "There is less substrate", "Enzymes stop being produced by the cell when it gets too hot"], 0, "The enzyme denatures, so fewer enzyme–substrate complexes form."],
      ["Km is…", ["The substrate concentration at half Vmax", "The maximum rate of reaction when all active sites are occupied", "The optimum temperature", "The enzyme concentration"], 0, "A low Km means high affinity for the substrate."],
      ["A competitive inhibitor…", ["Has a similar shape to the substrate and binds to the active site", "Binds elsewhere on the enzyme and changes the active site's shape", "Increases Vmax", "Permanently destroys the enzyme"], 0, "Adding more substrate outcompetes it, so Vmax can still be reached; Km rises."],
      ["A non-competitive inhibitor…", ["Lowers Vmax, and extra substrate does not overcome it", "Raises Km only, leaving Vmax unchanged at high substrate concentrations", "Binds to the active site", "Speeds up the reaction"], 0, "It binds at another site and distorts the active site."],
      ["Immobilised enzymes in alginate beads are useful because…", ["They can be reused and don't contaminate the product", "They always work faster than enzymes free in solution", "They never denature, at any temperature or pH", "They need no substrate"], 0, "They are also often more stable at extreme temperatures or pH."],
      ["Rate of catalase activity can be measured by…", ["Collecting the oxygen produced over time", "Measuring how quickly starch disappears with iodine solution", "Counting the enzyme molecules", "Adding Benedict's reagent"], 0, "Catalase breaks down hydrogen peroxide into water and oxygen."]],
    notes: [
`## How enzymes work
- Globular proteins with an **active site** complementary to a specific substrate → **specificity**.
- Form an **enzyme–substrate complex** → **lower activation energy** → products released, enzyme unchanged.
- **Lock and key**: rigid active site, exact fit. **Induced fit**: the active site changes shape slightly as the substrate binds (better model).
- Intracellular (e.g. catalase) and extracellular (e.g. amylase in saliva).

## Measuring rate
- **Product appearing**: catalase → volume of O₂ collected per minute.
- **Substrate disappearing**: amylase → starch–iodine colour fading, timed or with a **colorimeter**.
- Rate = 1 ÷ time, or the **initial rate** = gradient of the tangent at time 0.`,
`## Factors
| Factor | Effect |
|---|---|
| Temperature | Rises to an **optimum** (more kinetic energy, more collisions), then falls sharply as the enzyme **denatures** |
| pH | Optimum pH; away from it, ionic and hydrogen bonds break → active site changes. Use **buffers** to control pH |
| Enzyme concentration | Rate rises in proportion (if substrate is in excess) |
| Substrate concentration | Rate rises then levels off at **Vmax** (all active sites occupied) |

## Vmax and Km
- **Vmax** = maximum rate. **Km** (Michaelis–Menten constant) = substrate concentration at **½ Vmax**.
- **Low Km = high affinity** for the substrate.

## Inhibitors
| | Competitive | Non-competitive |
|---|---|---|
| Binds | Active site (similar shape to substrate) | Elsewhere, changing the active site |
| More substrate | Overcomes it | Doesn't help |
| Vmax | Unchanged | Lower |
| Km | Higher | Unchanged |

## Immobilised enzymes
Trapped in **alginate** beads: reusable, product not contaminated, often more stable. Used e.g. in lactose-free milk (lactase).`]},

  { n: "4", t: "Cell membranes and transport",
    parts: ["4.1 Fluid mosaic membranes", "4.2 Movement into and out of cells"],
    q: [
      ["The fluid mosaic model describes membranes as…", ["A phospholipid bilayer with proteins scattered through it that can move", "A rigid protein layer", "A double layer of proteins with a single layer of lipids on the outside", "A single layer of cholesterol"], 0, "'Fluid' = molecules move; 'mosaic' = proteins scattered like tiles."],
      ["Cholesterol in membranes…", ["Regulates fluidity and stability", "Carries glucose across the membrane by facilitated diffusion", "Acts as a receptor for hormones", "Forms channels"], 0, "It reduces fluidity at high temperatures and stops the membrane becoming too rigid when cold."],
      ["Glycoproteins on the cell surface act as…", ["Receptors and cell recognition markers", "Energy stores", "Enzymes that catalyse the reactions of aerobic respiration", "Channels for water only"], 0, "Important in cell signalling and in the immune system recognising self."],
      ["Facilitated diffusion…", ["Uses channel or carrier proteins and needs no ATP", "Moves substances against a concentration gradient using ATP from respiration", "Only moves water", "Involves vesicles"], 0, "It is passive: down the concentration gradient."],
      ["Active transport requires…", ["ATP and carrier proteins, moving substances against a gradient", "Only a concentration gradient", "Channel proteins and no energy from respiration at all", "Vesicles fusing with the membrane"], 0, "Example: the sodium–potassium pump."],
      ["Water moves by osmosis from…", ["A higher (less negative) to a lower (more negative) water potential", "A lower (more negative) to a higher (less negative) water potential", "Low solute to low solute", "Any direction randomly"], 0, "Pure water has a water potential of 0; adding solute makes it negative."],
      ["As a cell gets larger, its surface area : volume ratio…", ["Decreases", "Increases", "Stays the same", "Doubles"], 0, "Volume increases faster than surface area, which limits diffusion."],
      ["Bulk transport of large molecules out of a cell is called…", ["Exocytosis", "Endocytosis", "Osmosis", "Facilitated diffusion"], 0, "Vesicles fuse with the membrane; it requires ATP."]],
    notes: [
`## The fluid mosaic model
- **Phospholipid bilayer**: hydrophilic heads outward, hydrophobic tails inside → a barrier to polar molecules and ions.
- **Proteins**: **channel** proteins (pores for ions), **carrier** proteins (change shape), **receptors**, enzymes.
- **Cholesterol**: regulates **fluidity** and stability.
- **Glycolipids and glycoproteins**: carbohydrate chains on the outside for **cell recognition**, receptors and cell adhesion.

## Cell signalling
1. A **ligand** (e.g. a hormone) binds to a specific **receptor**.
2. This triggers a change inside the cell, often via a **second messenger** (e.g. cAMP), causing an amplified response.`,
`## Movement across membranes
| Process | Gradient | Energy | Proteins |
|---|---|---|---|
| Diffusion | Down | Passive | None (small, non-polar, e.g. O₂, CO₂) |
| Facilitated diffusion | Down | Passive | Channel or carrier |
| Osmosis | Water, high → low water potential | Passive | (aquaporins) |
| Active transport | **Against** | **ATP** | Carrier proteins (pumps) |
| Endocytosis / exocytosis | Bulk | **ATP** | Vesicles |

## Osmosis and water potential (ψ)
- Pure water ψ = 0; solutions are **negative**. Water moves from **higher** (less negative) to **lower** (more negative) ψ.
- Animal cells in a low ψ solution shrink (crenate); in high ψ they burst (**lysis**).
- Plant cells: in high ψ become **turgid** (wall stops bursting); in low ψ → **plasmolysis**.
- **Estimate ψ of a tissue**: potato pieces in a range of sucrose solutions, % change in mass vs concentration; where the line crosses 0 = no net movement.

## Surface area : volume
Bigger cells have a **smaller SA:V**, so diffusion is too slow for their needs. Practical: agar cubes with indicator in acid; calculate SA:V for each cube.`]},

  { n: "5", t: "The mitotic cell cycle",
    parts: ["5.1 Replication and division of nuclei and cells", "5.2 Chromosome behaviour in mitosis"],
    q: [
      ["During which phase of the cell cycle is DNA replicated?", ["S phase", "G1", "G2", "Mitosis"], 0, "S = synthesis. After it, each chromosome is two sister chromatids."],
      ["Telomeres…", ["Protect the ends of chromosomes from losing genes during replication", "Join sister chromatids together at the centromere until anaphase", "Attach to spindle fibres", "Code for histones"], 0, "A little of the telomere is lost each division instead of important genes."],
      ["Mitosis produces…", ["Two genetically identical daughter cells", "Four genetically different haploid cells", "Gametes", "Cells with half the chromosome number"], 0, "Used for growth, repair, replacement and asexual reproduction."],
      ["During metaphase…", ["Chromosomes line up on the equator of the spindle", "Sister chromatids are pulled to opposite poles of the cell by the spindle", "The nuclear envelope reforms", "Chromosomes condense for the first time"], 0, "Centromeres attach to spindle fibres at the equator."],
      ["During anaphase…", ["Centromeres divide and sister chromatids are pulled to opposite poles", "The nuclear envelope breaks down and the spindle starts to form from the centrioles", "Chromosomes line up", "Cytokinesis finishes"], 0, "Spindle fibres shorten, pulling chromatids centromere-first."],
      ["Stem cells are important because they…", ["Can divide and differentiate into specialised cells", "Never divide once they have formed in the embryo", "Are always cancerous", "Contain no DNA"], 0, "They replace and repair tissues."],
      ["A tumour forms when…", ["Cell division is no longer controlled", "Cells stop dividing", "Telomeres grow longer with every single cell division", "DNA is not replicated"], 0, "Uncontrolled mitosis, often from mutations in genes that control the cycle."],
      ["Chromosomes are made of DNA wound around…", ["Histone proteins", "Ribosomes", "Centrioles", "Phospholipids"], 0, "DNA + histones = chromatin."]],
    notes: [
`## Chromosome structure
DNA wound around **histone** proteins (chromatin). After replication, a chromosome is two identical **sister chromatids** joined at the **centromere**. **Telomeres** at the ends protect genes from being lost each division.

## The cell cycle
| Stage | What happens |
|---|---|
| **G1** | Cell grows, makes organelles and proteins |
| **S** | DNA replicated |
| **G2** | Grows further, checks DNA, prepares to divide |
| **Mitosis** | Nucleus divides |
| **Cytokinesis** | Cytoplasm divides |

G1 + S + G2 = **interphase** (most of the cycle).

## Why mitosis matters
Growth, repair, replacement of cells, asexual reproduction, and making the immune system's clones. It keeps the chromosome number the same and the cells **genetically identical**.

## Stem cells and cancer
- **Stem cells** divide by mitosis and can **differentiate** → replace damaged tissues.
- **Tumours**: uncontrolled mitosis, often after mutations in genes that regulate the cycle (more in chapter 6).`,
`## Stages of mitosis (animal cell)
| Stage | Key events |
|---|---|
| **Prophase** | Chromosomes condense (visible as two chromatids); centrioles move to poles; spindle forms; nuclear envelope breaks down |
| **Metaphase** | Chromosomes line up on the **equator**, centromeres attached to spindle fibres |
| **Anaphase** | Centromeres divide; sister chromatids pulled to **opposite poles** (V-shapes) |
| **Telophase** | Chromatids reach poles, uncoil; nuclear envelopes reform |
| **Cytokinesis** | Animal: membrane pinches in (cleavage furrow). Plant: **cell plate** forms |

Plant cells have **no centrioles** and form a cell plate instead of a furrow.

## In the practical
Root tip squash (e.g. onion or garlic), stained; identify stages from photomicrographs. **Mitotic index** = cells in mitosis ÷ total cells.`]},

  { n: "6", t: "Nucleic acids and protein synthesis",
    parts: ["6.1 Structure of nucleic acids and replication of DNA", "6.2 Protein synthesis"],
    q: [
      ["In DNA, adenine always pairs with…", ["Thymine, by two hydrogen bonds", "Guanine, by three hydrogen bonds", "Uracil", "Cytosine"], 0, "C–G pairs have three hydrogen bonds. In RNA, uracil replaces thymine."],
      ["Purines are…", ["Adenine and guanine (two rings)", "Cytosine and thymine (one ring)", "Uracil and thymine", "Ribose and deoxyribose"], 0, "A purine always pairs with a pyrimidine, keeping the helix the same width."],
      ["Nucleotides are joined in a strand by…", ["Phosphodiester bonds", "Peptide bonds", "Glycosidic bonds only", "Hydrogen bonds"], 0, "Between the phosphate of one nucleotide and the sugar of the next."],
      ["DNA replication is semi-conservative, meaning…", ["Each new molecule has one original strand and one new strand", "Both strands of each new molecule are made from new nucleotides", "The original molecule stays intact", "Only one strand is copied"], 0, "Shown by Meselson and Stahl's experiment with nitrogen isotopes."],
      ["DNA polymerase…", ["Joins new nucleotides to the growing strand in the 5'→3' direction", "Unwinds the helix by breaking hydrogen bonds between the bases", "Joins Okazaki fragments", "Makes mRNA"], 0, "Ligase joins the fragments on the lagging strand."],
      ["Transcription produces…", ["mRNA, using the DNA template strand", "A polypeptide", "tRNA, using the mRNA as a template in the ribosome", "Two DNA molecules"], 0, "RNA polymerase makes it in the nucleus."],
      ["The anticodon is found on…", ["tRNA", "mRNA", "DNA", "The ribosome's large subunit"], 0, "It pairs with the complementary codon on mRNA."],
      ["A deletion of one base usually has a large effect because it…", ["Causes a frameshift, changing every codon after it", "Only ever changes one amino acid in the polypeptide", "Never changes the protein", "Stops transcription"], 0, "Substitutions often change only one amino acid, or none (the code is degenerate)."]],
    notes: [
`## Nucleotides
Phosphate + pentose sugar + nitrogenous base. **DNA**: deoxyribose, bases A, T, C, G. **RNA**: ribose, A, U, C, G. **ATP** is a nucleotide too (adenine + ribose + 3 phosphates).
- **Purines** (2 rings): adenine, guanine. **Pyrimidines** (1 ring): cytosine, thymine, uracil.

## DNA structure
- Two **antiparallel** strands (one 5'→3', the other 3'→5'), sugar–phosphate backbone with **phosphodiester bonds**.
- Bases pair by **hydrogen bonds**: **A–T (2)**, **C–G (3)**. A **double helix**.

## Semi-conservative replication
1. **DNA helicase** breaks the hydrogen bonds → strands separate.
2. Free nucleotides pair with complementary bases on each template strand.
3. **DNA polymerase** joins them in the **5'→3'** direction.
4. **Leading strand**: continuous. **Lagging strand**: short fragments (Okazaki), joined by **DNA ligase**.
5. Each new molecule = one old strand + one new strand.`,
`## The genetic code
- A **gene** is a sequence of DNA that codes for a polypeptide.
- **Triplet** code (3 bases = 1 amino acid), **universal**, **degenerate** (several codons per amino acid), **non-overlapping**. **Start** codon AUG; **stop** codons end translation.

## Transcription (nucleus)
1. A gene unwinds; **RNA polymerase** pairs free RNA nucleotides with the **template strand**.
2. Makes **pre-mRNA**; **introns** (non-coding) are removed and **exons** joined (splicing) → mRNA leaves via a nuclear pore.

## Translation (ribosome)
1. mRNA binds to a ribosome; tRNA with a complementary **anticodon** brings each amino acid.
2. **Peptide bonds** form between adjacent amino acids; the ribosome moves along one codon at a time.
3. Ends at a **stop codon**.

## Gene mutations
| Type | Effect |
|---|---|
| **Substitution** | One codon changes: no change (degenerate), one amino acid changes (e.g. sickle cell), or a stop codon |
| **Insertion / deletion** | **Frameshift**: every codon after it is changed → usually a non-functional protein |`]},
];
