-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 3 of 11: run the parts in order.

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('05117ce2-15c7-555a-a9bd-1c29a274f5b4', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'ec3fa89f-4a23-5ec6-a404-406b7175f64c', 'Glycoproteins on the cell surface act as…', '["Enzymes that catalyse the reactions of aerobic respiration","Energy stores","Receptors and cell recognition markers","Channels for water only"]'::jsonb, 'Important in cell signalling and in the immune system recognising self.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('05117ce2-15c7-555a-a9bd-1c29a274f5b4', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('e70ca732-5910-5c08-a1e1-eb2a792762cd', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'ec3fa89f-4a23-5ec6-a404-406b7175f64c', 'Facilitated diffusion…', '["Uses channel or carrier proteins and needs no ATP","Involves vesicles","Moves substances against a concentration gradient using ATP from respiration","Only moves water"]'::jsonb, 'It is passive: down the concentration gradient.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('e70ca732-5910-5c08-a1e1-eb2a792762cd', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1f92cec4-220f-5ceb-aee2-e05fa60cd03c', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'ec3fa89f-4a23-5ec6-a404-406b7175f64c', 'Active transport requires…', '["Channel proteins and no energy from respiration at all","Only a concentration gradient","ATP and carrier proteins, moving substances against a gradient","Vesicles fusing with the membrane"]'::jsonb, 'Example: the sodium–potassium pump.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1f92cec4-220f-5ceb-aee2-e05fa60cd03c', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('49c69f90-6531-56c4-ac54-07bd1f588406', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'ec3fa89f-4a23-5ec6-a404-406b7175f64c', 'Water moves by osmosis from…', '["A lower (more negative) to a higher (less negative) water potential","Low solute to low solute","Any direction randomly","A higher (less negative) to a lower (more negative) water potential"]'::jsonb, 'Pure water has a water potential of 0; adding solute makes it negative.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('49c69f90-6531-56c4-ac54-07bd1f588406', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('942656c6-d41b-5f5f-a768-4c4d04b080be', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'ec3fa89f-4a23-5ec6-a404-406b7175f64c', 'As a cell gets larger, its surface area : volume ratio…', '["Stays the same","Increases","Decreases","Doubles"]'::jsonb, 'Volume increases faster than surface area, which limits diffusion.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('942656c6-d41b-5f5f-a768-4c4d04b080be', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('826d6e4d-d6be-5c37-a41e-ea5b2a2adfa3', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'ec3fa89f-4a23-5ec6-a404-406b7175f64c', 'Bulk transport of large molecules out of a cell is called…', '["Facilitated diffusion","Exocytosis","Osmosis","Endocytosis"]'::jsonb, 'Vesicles fuse with the membrane; it requires ATP.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('826d6e4d-d6be-5c37-a41e-ea5b2a2adfa3', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('7ca42e49-403c-5def-a0a7-46bdf220510f', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5', 'The mitotic cell cycle', 4) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('d978eb6d-09fd-5b55-a7b1-5102283cc553', '7ca42e49-403c-5def-a0a7-46bdf220510f', '5.1', 'Replication and division of nuclei and cells', 0, '## Chromosome structure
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
Growth, repair, replacement of cells, asexual reproduction, and making the immune system''s clones. It keeps the chromosome number the same and the cells **genetically identical**.

## Stem cells and cancer
- **Stem cells** divide by mitosis and can **differentiate** → replace damaged tissues.
- **Tumours**: uncontrolled mitosis, often after mutations in genes that regulate the cycle (more in chapter 6).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('96c47610-b04c-5e10-a948-f9b5c7ae1dea', '7ca42e49-403c-5def-a0a7-46bdf220510f', '5.2', 'Chromosome behaviour in mitosis', 1, '## Stages of mitosis (animal cell)
| Stage | Key events |
|---|---|
| **Prophase** | Chromosomes condense (visible as two chromatids); centrioles move to poles; spindle forms; nuclear envelope breaks down |
| **Metaphase** | Chromosomes line up on the **equator**, centromeres attached to spindle fibres |
| **Anaphase** | Centromeres divide; sister chromatids pulled to **opposite poles** (V-shapes) |
| **Telophase** | Chromatids reach poles, uncoil; nuclear envelopes reform |
| **Cytokinesis** | Animal: membrane pinches in (cleavage furrow). Plant: **cell plate** forms |

Plant cells have **no centrioles** and form a cell plate instead of a furrow.

## In the practical
Root tip squash (e.g. onion or garlic), stained; identify stages from photomicrographs. **Mitotic index** = cells in mitosis ÷ total cells.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('2059d614-a5f7-5e8b-a109-79866425ff54', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', 'Chapter 5 quiz', 'quiz', 60, 4) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('a81ea300-f966-53e9-aa6b-943711753b0c', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', '2059d614-a5f7-5e8b-a109-79866425ff54', 'During which phase of the cell cycle is DNA replicated?', '["Mitosis","G2","S phase","G1"]'::jsonb, 'S = synthesis. After it, each chromosome is two sister chromatids.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('a81ea300-f966-53e9-aa6b-943711753b0c', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('99aaa9b1-48b3-504d-a169-9d04f7c8cfff', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', '2059d614-a5f7-5e8b-a109-79866425ff54', 'Telomeres…', '["Attach to spindle fibres","Join sister chromatids together at the centromere until anaphase","Code for histones","Protect the ends of chromosomes from losing genes during replication"]'::jsonb, 'A little of the telomere is lost each division instead of important genes.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('99aaa9b1-48b3-504d-a169-9d04f7c8cfff', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('9f1086bf-a6ae-51ed-a874-f71b5463fe3b', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', '2059d614-a5f7-5e8b-a109-79866425ff54', 'Mitosis produces…', '["Four genetically different haploid cells","Gametes","Cells with half the chromosome number","Two genetically identical daughter cells"]'::jsonb, 'Used for growth, repair, replacement and asexual reproduction.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('9f1086bf-a6ae-51ed-a874-f71b5463fe3b', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('da507135-f2d5-55f6-ae84-bec353ee269a', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', '2059d614-a5f7-5e8b-a109-79866425ff54', 'During metaphase…', '["Sister chromatids are pulled to opposite poles of the cell by the spindle","The nuclear envelope reforms","Chromosomes line up on the equator of the spindle","Chromosomes condense for the first time"]'::jsonb, 'Centromeres attach to spindle fibres at the equator.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('da507135-f2d5-55f6-ae84-bec353ee269a', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1feebbf5-0833-5ef9-a6c1-8e5fee0184f5', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', '2059d614-a5f7-5e8b-a109-79866425ff54', 'During anaphase…', '["Centromeres divide and sister chromatids are pulled to opposite poles","Chromosomes line up","The nuclear envelope breaks down and the spindle starts to form from the centrioles","Cytokinesis finishes"]'::jsonb, 'Spindle fibres shorten, pulling chromatids centromere-first.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1feebbf5-0833-5ef9-a6c1-8e5fee0184f5', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('6f5e9ce7-81c2-5d9f-ad9c-c56c88c6db0b', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', '2059d614-a5f7-5e8b-a109-79866425ff54', 'Stem cells are important because they…', '["Contain no DNA","Can divide and differentiate into specialised cells","Never divide once they have formed in the embryo","Are always cancerous"]'::jsonb, 'They replace and repair tissues.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('6f5e9ce7-81c2-5d9f-ad9c-c56c88c6db0b', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('d6f0bba6-6a7a-51a2-afaf-5d76908841b5', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', '2059d614-a5f7-5e8b-a109-79866425ff54', 'A tumour forms when…', '["DNA is not replicated","Cell division is no longer controlled","Telomeres grow longer with every single cell division","Cells stop dividing"]'::jsonb, 'Uncontrolled mitosis, often from mutations in genes that control the cycle.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('d6f0bba6-6a7a-51a2-afaf-5d76908841b5', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('57c48459-4772-584a-a948-e02300462e9a', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7ca42e49-403c-5def-a0a7-46bdf220510f', '2059d614-a5f7-5e8b-a109-79866425ff54', 'Chromosomes are made of DNA wound around…', '["Ribosomes","Histone proteins","Centrioles","Phospholipids"]'::jsonb, 'DNA + histones = chromatin.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('57c48459-4772-584a-a948-e02300462e9a', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6', 'Nucleic acids and protein synthesis', 5) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('aeee81fa-ae90-5e7b-a9a5-8e164e8d9d36', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '6.1', 'Structure of nucleic acids and replication of DNA', 0, '## Nucleotides
Phosphate + pentose sugar + nitrogenous base. **DNA**: deoxyribose, bases A, T, C, G. **RNA**: ribose, A, U, C, G. **ATP** is a nucleotide too (adenine + ribose + 3 phosphates).
- **Purines** (2 rings): adenine, guanine. **Pyrimidines** (1 ring): cytosine, thymine, uracil.

## DNA structure
- Two **antiparallel** strands (one 5''→3'', the other 3''→5''), sugar–phosphate backbone with **phosphodiester bonds**.
- Bases pair by **hydrogen bonds**: **A–T (2)**, **C–G (3)**. A **double helix**.

## Semi-conservative replication
1. **DNA helicase** breaks the hydrogen bonds → strands separate.
2. Free nucleotides pair with complementary bases on each template strand.
3. **DNA polymerase** joins them in the **5''→3''** direction.
4. **Leading strand**: continuous. **Lagging strand**: short fragments (Okazaki), joined by **DNA ligase**.
5. Each new molecule = one old strand + one new strand.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('7b3a49e1-6b11-5ed1-a0bb-80577e12d25a', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '6.2', 'Protein synthesis', 1, '## The genetic code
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
| **Insertion / deletion** | **Frameshift**: every codon after it is changed → usually a non-functional protein |') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('3c41d7bc-d466-5312-a272-aa76bc5f7560', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', 'Chapter 6 quiz', 'quiz', 60, 5) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('165db1c9-faa7-52ed-a6d6-4adcd29e3b57', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '3c41d7bc-d466-5312-a272-aa76bc5f7560', 'In DNA, adenine always pairs with…', '["Thymine, by two hydrogen bonds","Uracil","Cytosine","Guanine, by three hydrogen bonds"]'::jsonb, 'C–G pairs have three hydrogen bonds. In RNA, uracil replaces thymine.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('165db1c9-faa7-52ed-a6d6-4adcd29e3b57', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('6a5f9e11-3fe3-5bf5-ae5e-0496661af905', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '3c41d7bc-d466-5312-a272-aa76bc5f7560', 'Purines are…', '["Cytosine and thymine (one ring)","Adenine and guanine (two rings)","Uracil and thymine","Ribose and deoxyribose"]'::jsonb, 'A purine always pairs with a pyrimidine, keeping the helix the same width.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('6a5f9e11-3fe3-5bf5-ae5e-0496661af905', 1) on conflict (question_id) do nothing;
