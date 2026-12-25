# Answer scheme
**AS Level Computer Science (9618) · Chapter 7: Ethics and ownership**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Explain [2 marks]
*P1 style, syllabus 7.1*

Explain why professional bodies publish a code of conduct for computing professionals.

**Mark points**

- 1 mark: sets out the standards of behaviour expected / guidance on acting ethically
- 1 mark: protects the public / maintains trust in the profession / gives a basis for disciplinary action

**Model answer**

- It sets out the **standards of ethical behaviour** expected, so members know how to act when facing a difficult decision.
- It **protects the public** and maintains **trust** in the profession, and gives the body a basis to **discipline** members who break it.

## 2. Discuss [6 marks]
*P1 style, syllabus 7.1*

> Anjali is a software engineer at a company in Ebene. She finds a bug in a payroll system that underpays some workers. Her manager tells her to say nothing so the system can launch on time.

Discuss the ethical issues in this situation and what Anjali should do. Refer to principles from a professional code of conduct.

**Mark points**

- Up to 6 marks from:
- Public principle: the workers would be harmed (underpaid), so the public interest must come first
- Product principle: software should meet the highest professional standards / known defects should not be released
- Client and employer principle: act in the best interest of the employer and client, but consistent with the public interest / launching a faulty system damages the employer's reputation and could lead to legal action
- Judgement principle: maintain integrity and independence in professional judgement, not just follow orders
- Management principle: managers should promote an ethical approach; the manager is not doing so
- Action: Anjali should document the bug and report it, escalate to more senior management if her manager refuses, and not sign off the system
- Consequence: workers underpaid / loss of trust / company could face legal action / Anjali could be disciplined by the professional body

**Model answer**

**Public principle**: software engineers must act in the **public interest**. Workers would be **underpaid**, which causes real financial harm, so staying quiet would break this principle.

**Product principle**: products should meet the **highest professional standards**. Releasing software with a **known defect** goes against this.

**Client and employer / Judgement principles**: Anjali should act in her **employer's best interest**, but not at the cost of the public. Launching a faulty payroll could lead to **complaints, legal action and damage to the company's reputation**, so reporting the bug actually protects the employer too. She must keep **integrity in her own judgement**, rather than simply follow an instruction she knows is wrong.

**Management principle**: her manager should be promoting ethical practice, and is not.

**What she should do**: **document** the bug and its effect, **report** it formally, and **escalate** to more senior management if her manager refuses. She should not sign off the system as working.

**Overall**: keeping quiet might save time, but the harm to workers and the risk to the company make reporting the only ethical choice.

## 3. Explain [2 marks]
*P1 style, syllabus 7.1*

Explain why copyright legislation is needed for software.

**Mark points**

- 1 mark: software is easy to copy and distribute digitally at almost no cost
- 1 mark: copyright protects the creator's work so they can control its use and earn money from it / rewards the investment in developing it / encourages innovation

**Model answer**

- Software can be **copied and distributed** very easily and at almost no cost.
- Copyright gives the creator **legal control** over copying and selling their work, so they can **earn a return** on the time and money spent developing it.

## 4. Compare [4 marks]
*P1 style, syllabus 7.1*

> A Mauritian start-up is choosing a licence for its new booking app.

Compare Free Software Foundation licensing with shareware licensing.

**Mark points**

- FSF, max 2: source code is provided / users are free to run, study, modify and redistribute the software / modified versions must be released under the same free licence (copyleft) / it may be sold, 'free' refers to freedom not price
- Shareware, max 2: users can try it free for a limited time or with limited features / they must pay to keep using it or for the full version / source code is not provided / users cannot modify or redistribute it
- Must be a comparison: max 3 if two separate descriptions with no comparison

**Model answer**

- **Source code**: an FSF licence **provides the source code**, but shareware **does not**.
- **Changes**: under FSF, users can **study, modify and share** the program, but any changed version must be released under the **same free terms** (copyleft). Shareware users **cannot modify or redistribute** it.
- **Payment**: FSF software can be given away or sold, because "free" means **freedom**. Shareware is a **free trial**, limited by **time or features**, and users must **pay** to keep using the full version.

## 5. Discuss [6 marks]
*P1 style, syllabus 7.1*

> A bank in Port Louis plans to replace most of its customer service staff with an AI chatbot that answers questions and approves small loans.

Discuss the social, economic and environmental impacts of the bank using Artificial Intelligence (AI) in this way.

**Mark points**

- Up to 6 marks, max 4 from any one area:
- Social: available 24/7 / faster answers / some customers (e.g. older people) may prefer human contact or struggle to use it / bias in training data could lead to unfair loan decisions / unclear accountability for a wrong decision / privacy of customer data used by the AI
- Economic: lower staffing costs for the bank / loss of customer service jobs / new jobs created in developing and maintaining AI / staff need retraining
- Environmental: training and running AI uses large amounts of electricity in data centres / fewer staff travelling to branches / hardware has an environmental cost
- A balanced answer with a conclusion is needed for full marks

**Model answer**

**Social**

- Customers can get help **24 hours a day** without queueing.
- Some customers, such as older people, may find a chatbot hard to use and prefer a **human**.
- If the AI was trained on **biased data**, it could **unfairly refuse loans** to some groups, and it is unclear **who is accountable** for a wrong decision.

**Economic**

- The bank **saves on staff costs**, but many customer service workers could **lose their jobs**.
- New jobs are created in **developing and monitoring** the AI, though staff would need **retraining**.

**Environmental**

- Training and running AI models in data centres uses **a lot of electricity**, adding to carbon emissions.
- Fewer customers may need to travel to a branch, reducing some travel.

**Conclusion**: the chatbot brings speed and savings, but the bank should keep human staff for complex cases and loan decisions, and check the AI for bias.
