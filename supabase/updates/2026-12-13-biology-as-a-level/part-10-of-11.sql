-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 10 of 11: run the parts in order.

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('0ef8c289-f635-5dbe-a5fd-deec999247c9', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '0948a9ab-e5c5-5d9b-a765-308772252bd7', 'Allopatric speciation happens when…', '["Populations in the same area stop interbreeding","A mutation occurs in one individual","Populations are separated geographically and become reproductively isolated","Species interbreed"]'::jsonb, 'Sympatric speciation happens in the same area, e.g. polyploidy or behavioural isolation.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('0ef8c289-f635-5dbe-a5fd-deec999247c9', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('d196e0d6-b2f5-5a2b-a9be-1adcfe805154', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'c9a8ed44-ddc5-5bca-a81e-62f63ab38b1a', '0948a9ab-e5c5-5d9b-a765-308772252bd7', 'DNA sequence data supports evolution because…', '["DNA never mutates, so sequences stay fixed over millions of years","Closely related species have more similar sequences","It shows fossils","All species have identical DNA"]'::jsonb, 'Differences accumulate over time, acting as a molecular clock.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('d196e0d6-b2f5-5a2b-a9be-1adcfe805154', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '18', 'Classification, biodiversity and conservation', 6) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('e44481b2-8ef3-5621-a27e-9fdbcc13e572', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', '18.1', 'Classification', 0, '## Classification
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
Not in the three domains (not cells). Classified by **nucleic acid** type (DNA or RNA) and whether it is single- or double-stranded.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('953d7d61-5191-505a-a515-9139e4baebef', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', '18.2', 'Biodiversity', 1, '## Key terms
**Ecosystem**, **niche**, **biodiversity** at three levels: ecosystems/habitats, **species** (richness + evenness), **genetic** diversity.

## Sampling
- **Random sampling** with **quadrats** (frame, point): species frequency, density, % cover (or ACFOR scale).
- **Transects** (line, belt) to show change across a gradient.
- **Mark–release–recapture** for mobile animals: **Lincoln index** N = (n₁ × n₂) ÷ m₂. Assumes marks don''t affect survival or wear off, a closed population and time to mix.

## Statistics
- **Simpson''s index**: D = 1 − Σ(n/N)². Near 1 = high diversity; near 0 = low.
- **Correlation**: Pearson''s r (normal data, linear) or **Spearman''s rₛ** (ranked/not normal). Values from −1 to +1. Correlation is not causation.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('522b5de5-0c94-5aee-ad85-54c5fd256154', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', '18.3', 'Conservation', 2, '## Why species become endangered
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

Restoring degraded habitats (e.g. replanting mangroves) also counts.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('d647657f-8dfa-584c-ab0b-ea8daa49d08a', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'Chapter 18 quiz', 'quiz', 60, 6) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('fbb5dcbb-0dd3-51cd-a184-7adabcc6af4e', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'd647657f-8dfa-584c-ab0b-ea8daa49d08a', 'The three domains are…', '["Animals, Plants and Fungi","Kingdom, Phylum and Class","Prokaryotes, Eukaryotes and Viruses","Archaea, Bacteria and Eukarya"]'::jsonb, 'Based largely on differences in rRNA and membrane lipids.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('fbb5dcbb-0dd3-51cd-a184-7adabcc6af4e', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('0e7eecb7-3402-5303-afbe-f31c43877204', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'd647657f-8dfa-584c-ab0b-ea8daa49d08a', 'Which is the correct order of taxonomic ranks?', '["Kingdom, domain, class, phylum, order, genus, family, species","Species, genus, order, family, class, phylum, kingdom","Domain, phylum, kingdom, order, class, family, genus, species","Domain, kingdom, phylum, class, order, family, genus, species"]'::jsonb, 'Mnemonic: Dear King Philip Came Over For Good Soup.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('0e7eecb7-3402-5303-afbe-f31c43877204', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('b8022093-4ada-56c7-a2b0-3db5e203f729', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'd647657f-8dfa-584c-ab0b-ea8daa49d08a', 'An ecological niche is…', '["All the organisms in an area","The role of a species in its ecosystem, including its habitat and interactions","Where an organism lives only","A population"]'::jsonb, 'Two species can''t occupy exactly the same niche for long (competitive exclusion).') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('b8022093-4ada-56c7-a2b0-3db5e203f729', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('30e2940b-0996-5c27-a494-a80b3efbd041', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'd647657f-8dfa-584c-ab0b-ea8daa49d08a', 'Simpson''s index of diversity takes into account…', '["Genetic diversity only","Only the number of species","Species richness and species evenness","Only the size of the largest population in the community"]'::jsonb, 'D = 1 − Σ(n/N)²; values near 1 mean high diversity.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('30e2940b-0996-5c27-a494-a80b3efbd041', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('3ebd8dfe-fc3d-55bb-a489-3ee9bb8664b3', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'd647657f-8dfa-584c-ab0b-ea8daa49d08a', 'The Lincoln index estimates…', '["Correlation","Plant cover in a quadrat","Species diversity","Population size of mobile animals by mark–release–recapture"]'::jsonb, 'N = (n₁ × n₂) ÷ m₂.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('3ebd8dfe-fc3d-55bb-a489-3ee9bb8664b3', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('a13a7a6b-cdf5-519b-a275-e641d5ce4778', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'd647657f-8dfa-584c-ab0b-ea8daa49d08a', 'Spearman''s rank correlation is used when…', '["Comparing two means","Data are not normally distributed or are ranked","Comparing observed and expected values","Data are always normally distributed with a linear relationship"]'::jsonb, 'Pearson''s is used for normally distributed continuous data with a linear relationship.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('a13a7a6b-cdf5-519b-a275-e641d5ce4778', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('219cec3c-017e-5425-a383-6af7f10e0110', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'd647657f-8dfa-584c-ab0b-ea8daa49d08a', 'A frozen zoo stores…', '["Fossils","Live animals in cold climates","Sperm, eggs and embryos at very low temperatures","Seeds"]'::jsonb, 'Used with IVF and surrogacy to help endangered species.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('219cec3c-017e-5425-a383-6af7f10e0110', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('d854b18b-920b-51cf-a067-75a3c995c8e2', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6c1d3f06-274f-5abf-ac9c-e5fe2577fdd9', 'd647657f-8dfa-584c-ab0b-ea8daa49d08a', 'CITES aims to…', '["Count all species","Breed endangered animals in zoos around the world","Control international trade in endangered species","Store seeds"]'::jsonb, 'IUCN produces the Red List of threatened species.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('d854b18b-920b-51cf-a067-75a3c995c8e2', 2) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('6f692df2-25d7-5bb1-a6a2-a0426c580949', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '19', 'Genetic technology', 7) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('afaeec97-5263-5c03-a4bc-1e24d095f3d9', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '19.1', 'Principles of genetic technology', 0, '## Recombinant DNA: the toolkit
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
**Microarrays** detect which genes are present or **expressed** in a sample (thousands at once). **Bioinformatics databases** store and compare sequences.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('7887c0ba-cb75-5552-a3b5-156aed8b0048', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '19.2', 'Genetic technology applied to medicine', 1, '## Making human proteins
GM organisms make **insulin**, **factor VIII** (haemophilia) and **adenosine deaminase (ADA)**: pure, identical to human, large quantities, fewer ethical/allergy problems.

## Genetic screening
Testing for alleles: **BRCA1/BRCA2** (breast cancer risk), **Huntington''s**, **cystic fibrosis**. Helps decisions (preventive treatment, embryo screening in IVF), but raises ethical issues: anxiety, insurance, choosing embryos, what to tell relatives.

## Gene therapy
Inserting a working allele into cells using a **vector** (viruses, liposomes):
- **SCID**: ADA gene into white blood cells.
- **Inherited eye diseases**: gene delivered into retinal cells.
Problems: temporary effects, immune reactions to vectors, the gene inserting in the wrong place.
Somatic cells only (germ-line therapy is not allowed in humans).

## Ethics
Who decides? Safety, consent, cost, access, "designer babies".') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('dbe94688-ad74-5ff4-a647-31e96c33a426', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '19.3', 'Genetically modified organisms in agriculture', 2, '## GM crops and animals
| Organism | Modification | Benefit |
|---|---|---|
| **GM salmon** | Growth hormone gene + promoter | Grows to market size faster |
| **Herbicide-resistant soybean** | Survives glyphosate | Spray weeds without harming the crop |
| **Insect-resistant (Bt) cotton** | Makes Bt toxin | Fewer insecticide sprays, higher yields |

## Arguments
**For**: higher yields, less pesticide, food security, less land needed.
**Against**: gene flow to wild relatives ("superweeds"), resistant pests, harm to non-target species, reduced biodiversity, seed costs and dependence on companies, GM salmon escaping. Social and ethical concerns about food labelling and choice.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('143143ce-9444-53a3-a909-f55d304180af', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', 'Chapter 19 quiz', 'quiz', 60, 7) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('24a9efb4-e8c6-548b-a482-b727a914bf96', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '143143ce-9444-53a3-a909-f55d304180af', 'Restriction enzymes…', '["Join DNA fragments together with phosphodiester bonds","Cut DNA at specific base sequences, often leaving sticky ends","Copy RNA into DNA","Separate DNA by size"]'::jsonb, 'DNA ligase then joins fragments with complementary sticky ends.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('24a9efb4-e8c6-548b-a482-b727a914bf96', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('b3e6c9dd-c89a-5b92-abd6-f728ba8c9247', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '143143ce-9444-53a3-a909-f55d304180af', 'Reverse transcriptase makes…', '["cDNA from an mRNA template","Proteins from mRNA","mRNA from DNA","Restriction fragments"]'::jsonb, 'Using mRNA avoids introns, so bacteria can express the gene.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('b3e6c9dd-c89a-5b92-abd6-f728ba8c9247', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('4d2a78b2-d95a-5fcf-ae44-239c7a414fb8', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '143143ce-9444-53a3-a909-f55d304180af', 'In PCR, the role of Taq polymerase is to…', '["Join sticky ends","Cut DNA","Build new DNA strands and survive the high denaturation temperature","Separate the two DNA strands by breaking the hydrogen bonds"]'::jsonb, 'It comes from a bacterium living in hot springs.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('4d2a78b2-d95a-5fcf-ae44-239c7a414fb8', 2) on conflict (question_id) do nothing;
