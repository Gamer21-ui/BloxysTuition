-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 9 of 11: run the parts in order.

insert into parts (id, chapter_id, number, title, sort, body) values ('fdb130b5-d307-5801-a2da-cc2165dda88b', 'a69ef518-fa08-5908-a514-cdcb20a75128', '16.1', 'Passage of information from parent to offspring', 0, '## Why meiosis
Halves the chromosome number (**diploid → haploid**) for gametes, so fertilisation restores it, and produces **genetic variation**.

## Stages (two divisions)
- **Meiosis I**: homologous chromosomes pair up (bivalents) → **crossing over** at **chiasmata** (prophase I) → pairs line up on the equator (metaphase I) → **homologous chromosomes** separate (anaphase I).
- **Meiosis II**: like mitosis: **sister chromatids** separate → **4 haploid**, genetically different cells.

## Sources of variation
1. **Crossing over** (new allele combinations on a chromosome).
2. **Independent assortment** of homologous pairs at metaphase I (and of chromatids at metaphase II).
3. **Random fertilisation** of gametes.
Plus mutation.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('e7f63b8b-3ae6-5102-a86b-62aa29dcc868', 'a69ef518-fa08-5908-a514-cdcb20a75128', '16.2', 'The roles of genes in determining the phenotype', 1, '## Key terms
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

Named genes: **TYR** (albinism, tyrosinase), **HBB** (sickle cell), **F8** (haemophilia), **HTT** (Huntington''s, dominant), **Le/le** (gibberellin, stem height).

## Chi-squared (χ²)
χ² = Σ (O − E)² ÷ E; degrees of freedom = number of classes − 1. If χ² < critical value at **p = 0.05**, the difference is due to chance (accept the null hypothesis).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('46df9701-755f-5645-af69-8a4cb8ef25a1', 'a69ef518-fa08-5908-a514-cdcb20a75128', '16.3', 'Gene control', 2, '## Gene control in prokaryotes: the lac operon
**Structural genes** code for enzymes (lacZ = β-galactosidase, lacY = permease); a **regulatory gene** codes for the **repressor**.
- **No lactose**: repressor binds the **operator** → RNA polymerase can''t transcribe.
- **Lactose present**: lactose binds the repressor → changes its shape → it leaves the operator → **transcription** → enzymes made.
An inducible system: enzymes only when needed.

## Eukaryotes
**Transcription factors** bind to DNA near genes (promoters) to switch transcription on or off.
**Gibberellin**: breaks down **DELLA proteins**, which normally block a transcription factor → growth genes (e.g. for stem elongation, amylase in germination) expressed.

Structural vs regulatory genes; repressible vs inducible enzymes.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('78aad9e2-47f8-5632-a9b8-1a4f63e164d0', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', 'Chapter 16 quiz', 'quiz', 60, 4) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('fac97f9f-e227-53eb-a881-606d587a8dc7', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', '78aad9e2-47f8-5632-a9b8-1a4f63e164d0', 'Crossing over happens during…', '["Prophase I of meiosis","Interphase","Anaphase II","Mitosis"]'::jsonb, 'Non-sister chromatids of homologous chromosomes exchange sections at chiasmata.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('fac97f9f-e227-53eb-a881-606d587a8dc7', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('e23432a1-d8d0-556d-ae47-41f0af59b32c', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', '78aad9e2-47f8-5632-a9b8-1a4f63e164d0', 'Independent assortment means…', '["Homologous pairs line up randomly at metaphase I","Genes never change","Chromatids separate at anaphase II","Gametes fuse randomly"]'::jsonb, 'With 23 pairs there are 2²³ possible combinations in humans.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('e23432a1-d8d0-556d-ae47-41f0af59b32c', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('4cef3bb6-de95-5eef-a915-212d4006c1e1', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', '78aad9e2-47f8-5632-a9b8-1a4f63e164d0', 'A test cross is a cross with…', '["A homozygous dominant individual","A sex-linked carrier","Another heterozygote","A homozygous recessive individual"]'::jsonb, 'The offspring ratio reveals whether the unknown parent is homozygous or heterozygous.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('4cef3bb6-de95-5eef-a915-212d4006c1e1', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('e27d7f8f-103a-5822-a90a-c08cf79afbda', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', '78aad9e2-47f8-5632-a9b8-1a4f63e164d0', 'The expected ratio from a dihybrid cross of two heterozygotes (unlinked genes) is…', '["1 : 2 : 1","9 : 3 : 3 : 1","3 : 1","1 : 1 : 1 : 1"]'::jsonb, 'Linkage or epistasis change this ratio.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('e27d7f8f-103a-5822-a90a-c08cf79afbda', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('250d6e39-02ca-5da2-a11b-632e9bf3186b', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', '78aad9e2-47f8-5632-a9b8-1a4f63e164d0', 'Haemophilia is more common in males because…', '["The F8 gene is on the X chromosome, and males have only one X","It is dominant","It is on the Y chromosome","Males have two X chromosomes and so twice the chance"]'::jsonb, 'A male with one recessive allele shows the condition.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('250d6e39-02ca-5da2-a11b-632e9bf3186b', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5ed2b266-9726-54a3-a750-5b00594a5479', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', '78aad9e2-47f8-5632-a9b8-1a4f63e164d0', 'The chi-squared test is used to…', '["Find the mean","Test whether the difference between observed and expected results is significant","Measure the strength of correlation between two variables","Compare two means"]'::jsonb, 'If χ² is greater than the critical value at p = 0.05, reject the null hypothesis.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5ed2b266-9726-54a3-a750-5b00594a5479', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('0bc2b7e5-42ff-5386-ad70-dfeb24200d30', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', '78aad9e2-47f8-5632-a9b8-1a4f63e164d0', 'In the lac operon, when lactose is present…', '["β-galactosidase is never made","Lactose is made","It binds to the repressor, so RNA polymerase can transcribe the structural genes","The repressor binds to the operator and blocks RNA polymerase"]'::jsonb, 'This makes the enzymes for lactose use only when lactose is available.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('0bc2b7e5-42ff-5386-ad70-dfeb24200d30', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('fb818169-ba3c-58a7-ac15-9a2541a11bcb', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a69ef518-fa08-5908-a514-cdcb20a75128', '78aad9e2-47f8-5632-a9b8-1a4f63e164d0', 'Gibberellin promotes stem elongation by…', '["Causing DELLA proteins to be broken down","Increasing the amount of DELLA protein in the cells","Binding to DNA directly","Stopping transcription factors"]'::jsonb, 'DELLA proteins inhibit transcription factors; removing them lets growth genes be expressed.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('fb818169-ba3c-58a7-ac15-9a2541a11bcb', 0) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '17', 'Selection and evolution', 5) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('faa71a4e-9527-5a31-ab29-d19dac5bc75c', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '17.1', 'Variation', 0, '## Variation
| Continuous | Discontinuous |
|---|---|
| Any value in a range (height, mass) | Distinct categories (blood group) |
| Many genes (polygenic) + environment | One or a few genes, little environmental effect |
| Histogram, normal distribution | Bar chart |

## The t-test
Compares the **means** of two samples (e.g. leaf length in sun vs shade).
Null hypothesis: no significant difference. Degrees of freedom = n₁ + n₂ − 2. If t > critical value at **p = 0.05** → significant difference.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('f8ad57dc-917e-551c-a4dc-48df4b458303', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '17.2', 'Natural and artificial selection', 1, '## Natural selection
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
- **Dairy cattle** for high milk yield (bulls judged by their daughters'' yields).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('f32721fc-bb4b-57e4-a030-a764310788d1', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '17.3', 'Evolution', 2, '## Evidence from DNA
Species that are more closely related have more similar **DNA** (and protein) sequences. Mutations accumulate at a fairly steady rate → the number of differences estimates how long ago two species diverged.

## Speciation
A **species** = organisms that can interbreed to produce fertile offspring. New species form when populations become **reproductively isolated**:
- **Allopatric**: geographical barrier (river, mountain, sea) → different selection pressures and drift → can no longer interbreed.
- **Sympatric**: same area: **polyploidy** (common in plants), behavioural or ecological isolation (different flowering times, mating behaviour).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('0948a9ab-e5c5-5d9b-a765-308772252bd7', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', 'Chapter 17 quiz', 'quiz', 60, 5) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5ae324b0-832a-5cde-a97f-bf3a875f7b3f', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '0948a9ab-e5c5-5d9b-a765-308772252bd7', 'Continuous variation is usually caused by…', '["Many genes plus the environment","Only mutations","Only the environment","A single gene with two alleles"]'::jsonb, 'Example: height. Shown as a histogram with a normal distribution.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5ae324b0-832a-5cde-a97f-bf3a875f7b3f', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('83322534-12da-5ec6-a9bb-9e59299718d2', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '0948a9ab-e5c5-5d9b-a765-308772252bd7', 'The t-test compares…', '["Species diversity","Observed and expected results","Two variables for correlation","The means of two sets of data"]'::jsonb, 'If t is greater than the critical value at p = 0.05, the difference is significant.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('83322534-12da-5ec6-a9bb-9e59299718d2', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('bb51d0c8-41cf-5a5f-ae89-bc985256bc3c', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '0948a9ab-e5c5-5d9b-a765-308772252bd7', 'Directional selection…', '["Favours one extreme, shifting the mean","Causes no change","Favours both extremes","Favours the average, so the range gets narrower"]'::jsonb, 'Example: antibiotic resistance.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('bb51d0c8-41cf-5a5f-ae89-bc985256bc3c', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('037e2f2a-64fb-53b3-a333-de507b798ed9', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '0948a9ab-e5c5-5d9b-a765-308772252bd7', 'Genetic drift has the biggest effect in…', '["Bacteria only","Large populations","Populations with no mutations","Small populations"]'::jsonb, 'Chance changes in allele frequency matter more when there are few individuals.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('037e2f2a-64fb-53b3-a333-de507b798ed9', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5b35904e-0825-597e-a1bd-d96871ac5e35', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '0948a9ab-e5c5-5d9b-a765-308772252bd7', 'In the Hardy–Weinberg equation, 2pq represents…', '["The frequency of the dominant allele","Homozygous recessives","The frequency of heterozygotes","Homozygous dominants"]'::jsonb, 'p² + 2pq + q² = 1 and p + q = 1.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5b35904e-0825-597e-a1bd-d96871ac5e35', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('193ee6e5-29d2-563d-a220-8fbb1fa565d9', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '0948a9ab-e5c5-5d9b-a765-308772252bd7', 'Breeding dairy cattle for high milk yield is an example of…', '["Artificial selection","Genetic drift","Natural selection","Allopatric speciation"]'::jsonb, 'Humans choose which individuals breed.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('193ee6e5-29d2-563d-a220-8fbb1fa565d9', 0) on conflict (question_id) do nothing;
