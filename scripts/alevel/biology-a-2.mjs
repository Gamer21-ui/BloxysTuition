// Cambridge International AS & A Level Biology 9700 · A Level topics 16–19.

export default [
  { n: "16", t: "Inheritance",
    parts: ["16.1 Passage of information from parent to offspring", "16.2 The roles of genes in determining the phenotype", "16.3 Gene control"],
    q: [
      ["Crossing over happens during…", ["Prophase I of meiosis", "Anaphase II", "Mitosis", "Interphase"], 0, "Non-sister chromatids of homologous chromosomes exchange sections at chiasmata."],
      ["Independent assortment means…", ["Homologous pairs line up randomly at metaphase I", "Chromatids separate at anaphase II", "Gametes fuse randomly", "Genes never change"], 0, "With 23 pairs there are 2²³ possible combinations in humans."],
      ["A test cross is a cross with…", ["A homozygous recessive individual", "A homozygous dominant individual", "Another heterozygote", "A sex-linked carrier"], 0, "The offspring ratio reveals whether the unknown parent is homozygous or heterozygous."],
      ["The expected ratio from a dihybrid cross of two heterozygotes (unlinked genes) is…", ["9 : 3 : 3 : 1", "3 : 1", "1 : 1 : 1 : 1", "1 : 2 : 1"], 0, "Linkage or epistasis change this ratio."],
      ["Haemophilia is more common in males because…", ["The F8 gene is on the X chromosome, and males have only one X", "It is dominant", "It is on the Y chromosome", "Males have two X chromosomes and so twice the chance"], 0, "A male with one recessive allele shows the condition."],
      ["The chi-squared test is used to…", ["Test whether the difference between observed and expected results is significant", "Find the mean", "Measure the strength of correlation between two variables", "Compare two means"], 0, "If χ² is greater than the critical value at p = 0.05, reject the null hypothesis."],
      ["In the lac operon, when lactose is present…", ["It binds to the repressor, so RNA polymerase can transcribe the structural genes", "The repressor binds to the operator and blocks RNA polymerase", "Lactose is made", "β-galactosidase is never made"], 0, "This makes the enzymes for lactose use only when lactose is available."],
      ["Gibberellin promotes stem elongation by…", ["Causing DELLA proteins to be broken down", "Binding to DNA directly", "Stopping transcription factors", "Increasing the amount of DELLA protein in the cells"], 0, "DELLA proteins inhibit transcription factors; removing them lets growth genes be expressed."]],
    notes: [
`## Why meiosis
Halves the chromosome number (**diploid → haploid**) for gametes, so fertilisation restores it, and produces **genetic variation**.

## Stages (two divisions)
- **Meiosis I**: homologous chromosomes pair up (bivalents) → **crossing over** at **chiasmata** (prophase I) → pairs line up on the equator (metaphase I) → **homologous chromosomes** separate (anaphase I).
- **Meiosis II**: like mitosis: **sister chromatids** separate → **4 haploid**, genetically different cells.

## Sources of variation
1. **Crossing over** (new allele combinations on a chromosome).
2. **Independent assortment** of homologous pairs at metaphase I (and of chromatids at metaphase II).
3. **Random fertilisation** of gametes.
Plus mutation.`,
`## Key terms
Gene, **allele**, locus, **dominant**, **recessive**, **codominant**, homozygous, heterozygous, genotype, phenotype, F1, F2, **test cross**.

## Types of cross
| Type | Example | Watch for |
|---|---|---|
| Monohybrid | Tall × dwarf (Le/le, gibberellin) | 3 : 1 |
| Codominance | Sickle cell (HBB): Hᴬ Hᴬ, Hᴬ Hˢ, Hˢ Hˢ | 1 : 2 : 1 |
| Multiple alleles | ABO blood groups | Iᴬ and Iᴮ codominant, i recessive |
| Sex linkage | Haemophilia (F8 on X) | Write Xᴴ Xʰ; males hemizygous |
| Dihybrid | Two genes | 9 : 3 : 3 : 1 if unlinked |
| **Autosomal linkage** | Genes on the same chromosome | Mostly parental types; recombinants from crossing over |
| **Epistasis** | One gene masks another | Ratios like 9 : 3 : 4 or 12 : 3 : 1 |

Named genes: **TYR** (albinism, tyrosinase), **HBB** (sickle cell), **F8** (haemophilia), **HTT** (Huntington's, dominant), **Le/le** (gibberellin, stem height).

## Chi-squared (χ²)
χ² = Σ (O − E)² ÷ E; degrees of freedom = number of classes − 1. If χ² < critical value at **p = 0.05**, the difference is due to chance (accept the null hypothesis).`,
`## Gene control in prokaryotes: the lac operon
**Structural genes** code for enzymes (lacZ = β-galactosidase, lacY = permease); a **regulatory gene** codes for the **repressor**.
- **No lactose**: repressor binds the **operator** → RNA polymerase can't transcribe.
- **Lactose present**: lactose binds the repressor → changes its shape → it leaves the operator → **transcription** → enzymes made.
An inducible system: enzymes only when needed.

## Eukaryotes
**Transcription factors** bind to DNA near genes (promoters) to switch transcription on or off.
**Gibberellin**: breaks down **DELLA proteins**, which normally block a transcription factor → growth genes (e.g. for stem elongation, amylase in germination) expressed.

Structural vs regulatory genes; repressible vs inducible enzymes.`]},

  { n: "17", t: "Selection and evolution",
    parts: ["17.1 Variation", "17.2 Natural and artificial selection", "17.3 Evolution"],
    q: [
      ["Continuous variation is usually caused by…", ["Many genes plus the environment", "A single gene with two alleles", "Only the environment", "Only mutations"], 0, "Example: height. Shown as a histogram with a normal distribution."],
      ["The t-test compares…", ["The means of two sets of data", "Observed and expected results", "Two variables for correlation", "Species diversity"], 0, "If t is greater than the critical value at p = 0.05, the difference is significant."],
      ["Directional selection…", ["Favours one extreme, shifting the mean", "Favours the average, so the range gets narrower", "Favours both extremes", "Causes no change"], 0, "Example: antibiotic resistance."],
      ["Genetic drift has the biggest effect in…", ["Small populations", "Large populations", "Populations with no mutations", "Bacteria only"], 0, "Chance changes in allele frequency matter more when there are few individuals."],
      ["In the Hardy–Weinberg equation, 2pq represents…", ["The frequency of heterozygotes", "The frequency of the dominant allele", "Homozygous recessives", "Homozygous dominants"], 0, "p² + 2pq + q² = 1 and p + q = 1."],
      ["Breeding dairy cattle for high milk yield is an example of…", ["Artificial selection", "Natural selection", "Genetic drift", "Allopatric speciation"], 0, "Humans choose which individuals breed."],
      ["Allopatric speciation happens when…", ["Populations are separated geographically and become reproductively isolated", "Populations in the same area stop interbreeding", "A mutation occurs in one individual", "Species interbreed"], 0, "Sympatric speciation happens in the same area, e.g. polyploidy or behavioural isolation."],
      ["DNA sequence data supports evolution because…", ["Closely related species have more similar sequences", "All species have identical DNA", "DNA never mutates, so sequences stay fixed over millions of years", "It shows fossils"], 0, "Differences accumulate over time, acting as a molecular clock."]],
    notes: [
`## Variation
| Continuous | Discontinuous |
|---|---|
| Any value in a range (height, mass) | Distinct categories (blood group) |
| Many genes (polygenic) + environment | One or a few genes, little environmental effect |
| Histogram, normal distribution | Bar chart |

## The t-test
Compares the **means** of two samples (e.g. leaf length in sun vs shade).
Null hypothesis: no significant difference. Degrees of freedom = n₁ + n₂ − 2. If t > critical value at **p = 0.05** → significant difference.`,
`## Natural selection
Overproduction → variation (mutation, meiosis) → **selection pressure** (predation, disease, competition) → individuals with advantageous alleles survive and reproduce → allele frequency changes.

| Type | Favours | Example |
|---|---|---|
| **Stabilising** | The average | Human birth mass |
| **Directional** | One extreme | Antibiotic resistance |
| **Disruptive** | Both extremes | Two beak sizes for two food types |

## Chance effects
- **Genetic drift**: random changes in small populations.
- **Founder effect**: a few individuals start a new population with only some alleles.
- **Bottleneck**: a population crashes, losing variation.

## Hardy–Weinberg
p + q = 1; **p² + 2pq + q² = 1** (p = dominant allele, q = recessive; q² = homozygous recessive frequency). Assumes a large population, random mating, no selection, migration or mutation.

## Artificial selection
Humans choose parents with the desired traits over many generations:
- Disease-resistant varieties of **wheat and rice**.
- **Inbreeding and hybridisation** in **maize** (hybrid vigour: uniform, high-yield F1).
- **Dairy cattle** for high milk yield (bulls judged by their daughters' yields).`,
`## Evidence from DNA
Species that are more closely related have more similar **DNA** (and protein) sequences. Mutations accumulate at a fairly steady rate → the number of differences estimates how long ago two species diverged.

## Speciation
A **species** = organisms that can interbreed to produce fertile offspring. New species form when populations become **reproductively isolated**:
- **Allopatric**: geographical barrier (river, mountain, sea) → different selection pressures and drift → can no longer interbreed.
- **Sympatric**: same area: **polyploidy** (common in plants), behavioural or ecological isolation (different flowering times, mating behaviour).`]},

  { n: "18", t: "Classification, biodiversity and conservation",
    parts: ["18.1 Classification", "18.2 Biodiversity", "18.3 Conservation"],
    q: [
      ["The three domains are…", ["Archaea, Bacteria and Eukarya", "Animals, Plants and Fungi", "Prokaryotes, Eukaryotes and Viruses", "Kingdom, Phylum and Class"], 0, "Based largely on differences in rRNA and membrane lipids."],
      ["Which is the correct order of taxonomic ranks?", ["Domain, kingdom, phylum, class, order, family, genus, species", "Kingdom, domain, class, phylum, order, genus, family, species", "Species, genus, order, family, class, phylum, kingdom", "Domain, phylum, kingdom, order, class, family, genus, species"], 0, "Mnemonic: Dear King Philip Came Over For Good Soup."],
      ["An ecological niche is…", ["The role of a species in its ecosystem, including its habitat and interactions", "Where an organism lives only", "All the organisms in an area", "A population"], 0, "Two species can't occupy exactly the same niche for long (competitive exclusion)."],
      ["Simpson's index of diversity takes into account…", ["Species richness and species evenness", "Only the number of species", "Only the size of the largest population in the community", "Genetic diversity only"], 0, "D = 1 − Σ(n/N)²; values near 1 mean high diversity."],
      ["The Lincoln index estimates…", ["Population size of mobile animals by mark–release–recapture", "Plant cover in a quadrat", "Species diversity", "Correlation"], 0, "N = (n₁ × n₂) ÷ m₂."],
      ["Spearman's rank correlation is used when…", ["Data are not normally distributed or are ranked", "Comparing two means", "Comparing observed and expected values", "Data are always normally distributed with a linear relationship"], 0, "Pearson's is used for normally distributed continuous data with a linear relationship."],
      ["A frozen zoo stores…", ["Sperm, eggs and embryos at very low temperatures", "Live animals in cold climates", "Seeds", "Fossils"], 0, "Used with IVF and surrogacy to help endangered species."],
      ["CITES aims to…", ["Control international trade in endangered species", "Count all species", "Breed endangered animals in zoos around the world", "Store seeds"], 0, "IUCN produces the Red List of threatened species."]],
    notes: [
`## Classification
- **Species**: interbreed to produce fertile offspring (biological concept); also morphological and ecological species concepts.
- **Taxonomic hierarchy**: domain, kingdom, phylum, class, order, family, genus, species. Binomial names: *Homo sapiens*.

## Three domains
| | Bacteria | Archaea | Eukarya |
|---|---|---|---|
| Cell type | Prokaryotic | Prokaryotic | Eukaryotic |
| Cell wall | Peptidoglycan | No peptidoglycan | Varies |
| Membrane lipids | Ester-linked | **Ether-linked**, branched | Ester-linked |
| Ribosomes | 70S | 70S (different proteins) | 80S |

**Eukarya kingdoms**: Protoctista, Fungi, Plantae, Animalia. Know their key features.

## Viruses
Not in the three domains (not cells). Classified by **nucleic acid** type (DNA or RNA) and whether it is single- or double-stranded.`,
`## Key terms
**Ecosystem**, **niche**, **biodiversity** at three levels: ecosystems/habitats, **species** (richness + evenness), **genetic** diversity.

## Sampling
- **Random sampling** with **quadrats** (frame, point): species frequency, density, % cover (or ACFOR scale).
- **Transects** (line, belt) to show change across a gradient.
- **Mark–release–recapture** for mobile animals: **Lincoln index** N = (n₁ × n₂) ÷ m₂. Assumes marks don't affect survival or wear off, a closed population and time to mix.

## Statistics
- **Simpson's index**: D = 1 − Σ(n/N)². Near 1 = high diversity; near 0 = low.
- **Correlation**: Pearson's r (normal data, linear) or **Spearman's rₛ** (ranked/not normal). Values from −1 to +1. Correlation is not causation.`,
`## Why species become endangered
Habitat loss, climate change, overhunting/overfishing, pollution, **invasive alien species** (outcompete, prey on, or bring disease to native species).

## Protecting them
- **National parks / marine parks**: protect whole habitats.
- **Zoos**: captive breeding, education, research, reintroduction.
- **Frozen zoos**: store sperm, eggs, embryos.
- **Assisted reproduction**: **IVF**, **embryo transfer**, **surrogacy** (a related species can carry the embryo).
- **Botanic gardens and seed banks**: store seeds (dried, cold), test germination regularly.
- **Culling or controlling** invasive species.

## International organisations
- **IUCN**: Red List of threatened species.
- **CITES**: controls international **trade** in endangered species and their products.

Restoring degraded habitats (e.g. replanting mangroves) also counts.`]},

  { n: "19", t: "Genetic technology",
    parts: ["19.1 Principles of genetic technology", "19.2 Genetic technology applied to medicine", "19.3 Genetically modified organisms in agriculture"],
    q: [
      ["Restriction enzymes…", ["Cut DNA at specific base sequences, often leaving sticky ends", "Join DNA fragments together with phosphodiester bonds", "Copy RNA into DNA", "Separate DNA by size"], 0, "DNA ligase then joins fragments with complementary sticky ends."],
      ["Reverse transcriptase makes…", ["cDNA from an mRNA template", "mRNA from DNA", "Proteins from mRNA", "Restriction fragments"], 0, "Using mRNA avoids introns, so bacteria can express the gene."],
      ["In PCR, the role of Taq polymerase is to…", ["Build new DNA strands and survive the high denaturation temperature", "Cut DNA", "Separate the two DNA strands by breaking the hydrogen bonds", "Join sticky ends"], 0, "It comes from a bacterium living in hot springs."],
      ["In gel electrophoresis, DNA moves towards the…", ["Positive electrode, smaller fragments moving further", "Negative electrode, larger fragments moving further", "Positive electrode, larger fragments moving further", "Middle of the gel"], 0, "DNA is negatively charged because of its phosphate groups."],
      ["Fluorescent marker genes (e.g. GFP) are used to…", ["Identify cells that have taken up the recombinant plasmid", "Cut DNA", "Make insulin in the bacteria that take up the plasmid", "Kill bacteria"], 0, "They replace antibiotic resistance markers in many cases."],
      ["Insulin made by GM bacteria is advantageous because it…", ["Is identical to human insulin and can be made in large amounts", "Comes from pigs", "Needs no purification", "Is a different hormone that works faster than human insulin"], 0, "Fewer allergic reactions and ethical objections than animal insulin."],
      ["Gene therapy for SCID involves…", ["Inserting a working ADA gene into the patient's cells using a vector", "Giving antibiotics", "A bone marrow transplant from any donor, even if not matched", "Removing the immune system"], 0, "Vectors include viruses and liposomes; effects can be temporary."],
      ["Insect-resistant (Bt) cotton reduces…", ["The need for insecticide sprays", "Crop yield", "The cost of seeds", "Genetic diversity of pests to zero"], 0, "Concerns: resistant pests evolving, effects on non-target insects, seed costs for farmers."]],
    notes: [
`## Recombinant DNA: the toolkit
| Tool | Job |
|---|---|
| **Restriction enzymes** | Cut DNA at specific sequences, leaving **sticky ends** |
| **DNA ligase** | Joins sticky ends (phosphodiester bonds) |
| **Plasmids** | Vectors that carry the gene into bacteria |
| **Reverse transcriptase** | mRNA → **cDNA** (no introns) |
| **Promoter** | Must be added so the gene is transcribed in the host |
| **Marker genes** (fluorescence, e.g. GFP) | Show which cells took up the gene |

**Gene editing** (e.g. CRISPR–Cas9) changes a specific sequence in a genome.

## PCR (copies DNA)
1. **95 °C**: strands separate (denature).
2. **~55 °C**: **primers** anneal.
3. **72 °C**: **Taq polymerase** extends new strands.
Each cycle doubles the DNA.

## Gel electrophoresis
DNA (negative) moves to the **positive** electrode; **smaller fragments move further**. Used in genetic fingerprinting and checking PCR products.

## Microarrays and databases
**Microarrays** detect which genes are present or **expressed** in a sample (thousands at once). **Bioinformatics databases** store and compare sequences.`,
`## Making human proteins
GM organisms make **insulin**, **factor VIII** (haemophilia) and **adenosine deaminase (ADA)**: pure, identical to human, large quantities, fewer ethical/allergy problems.

## Genetic screening
Testing for alleles: **BRCA1/BRCA2** (breast cancer risk), **Huntington's**, **cystic fibrosis**. Helps decisions (preventive treatment, embryo screening in IVF), but raises ethical issues: anxiety, insurance, choosing embryos, what to tell relatives.

## Gene therapy
Inserting a working allele into cells using a **vector** (viruses, liposomes):
- **SCID**: ADA gene into white blood cells.
- **Inherited eye diseases**: gene delivered into retinal cells.
Problems: temporary effects, immune reactions to vectors, the gene inserting in the wrong place.
Somatic cells only (germ-line therapy is not allowed in humans).

## Ethics
Who decides? Safety, consent, cost, access, "designer babies".`,
`## GM crops and animals
| Organism | Modification | Benefit |
|---|---|---|
| **GM salmon** | Growth hormone gene + promoter | Grows to market size faster |
| **Herbicide-resistant soybean** | Survives glyphosate | Spray weeds without harming the crop |
| **Insect-resistant (Bt) cotton** | Makes Bt toxin | Fewer insecticide sprays, higher yields |

## Arguments
**For**: higher yields, less pesticide, food security, less land needed.
**Against**: gene flow to wild relatives ("superweeds"), resistant pests, harm to non-target species, reduced biodiversity, seed costs and dependence on companies, GM salmon escaping. Social and ethical concerns about food labelling and choice.`]},
];
