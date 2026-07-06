---
name: pdf-read
description: Read and audit mathematical PDFs, TeX sources, arXiv papers, lecture notes, or mathematical claims when the user provides a PDF or TeX input together with a depth command such as depth1, depth2, depth3, depth+1, depth+2, depth+3, depth=1, depth=2, depth=3, d1, d2, or d3. Use for research-level mathematical reading, notation extraction, project relevance analysis, proof dependency checks, correctness risk analysis, external literature comparison, examples, and deep proof audits.
---

# PDF Read

Use this skill when the user provides or refers to a mathematical PDF, TeX source, arXiv link, lecture note, theorem, proof, bibliography entry, or mathematical claim and includes a depth command.

The skill is for research-level mathematical reading and auditing. It is especially useful for algebraic geometry, abelian varieties, twisted sheaves, gerbes, stacks, derived categories, Fourier--Mukai transforms, homological algebra, number theory, and adjacent areas.

For usage examples, see `references/USAGE.txt`.

## Trigger And Depth Parsing

Recognize these depth commands:

- `depth1`, `depth=1`, `depth+1`, `d1`
- `depth2`, `depth=2`, `depth+2`, `d2`
- `depth3`, `depth=3`, `depth+3`, `d3`

If the user provides a PDF or TeX file and asks to read it without a depth command, ask which depth to use unless the surrounding instruction clearly implies a depth.

If the user says "go deeper", "deep dive", "audit the proof", "explain the proof", or asks about a named theorem, proposition, lemma, definition, proof step, or example, use `depth3` for that target.

Do not introduce a separate lecture mode. If the user asks for lecture-style exposition, answer within the nearest appropriate depth, usually `depth3`.

## Core Purpose

Produce a rigorous mathematical reading report that separates:

1. what the source explicitly states;
2. what has only been restated or paraphrased;
3. what has been checked locally in the current session;
4. what depends on external references;
5. what may be useful for the user's project;
6. what remains uncertain, unchecked, or possibly problematic.

Never report that a result is correct merely because the paper states it or because another source cites it. Treat correctness as a scoped audit judgment.

## Source Handling

Prefer TeX source when available because it preserves theorem environments, labels, symbols, and bibliography keys.

For PDFs:

1. Extract title, authors, abstract, theorem statements, definitions, examples, references, and section structure.
2. Inspect diagrams, tables, and mathematical displays when they carry mathematical content.
3. Do not rely only on the abstract.
4. If extraction, OCR, page references, or diagram inspection is incomplete, state the limitation.

For TeX:

1. Search theorem-like environments, labels, citations, macros, and TODO comments.
2. Track definitions before first use.
3. Preserve the source's labels and citation keys when they help the audit.

If working inside a repository, follow active repository instructions such as `AGENTS.md`. In the user's draft workspace, inspect project context such as `AGENTS.md`, `notes/personal/problem_statement.md`, `draft/symbols.md`, `draft/main.tex`, and relevant `notes/` files when project relevance is requested or useful.

## Reliability Labels

Use these labels throughout the report:

- `Paper states`: the source explicitly states the result.
- `Restated`: the result has been paraphrased without independent verification.
- `Checked locally`: the step or claim has been checked for internal consistency.
- `Depends on cited result`: the step relies on an external theorem, lemma, proposition, or standard reference.
- `Plausible but unchecked`: no contradiction has been found, but the claim has not been independently verified.
- `Needs verification`: a specific assumption, citation, construction, or proof step must be checked.
- `Possible issue`: there is a concrete reason to suspect an error, ambiguity, missing hypothesis, type mismatch, sign problem, or citation problem.
- `Out of scope`: the current information, tools, or access do not allow the check.

Avoid vague judgments such as "seems fine" unless the scope and reason for uncertainty are explicit.

## Project Relevance Requirement

Every depth must include a section near the beginning titled:

```markdown
## Project relevance
```

To determine project relevance:

1. Use project context explicitly provided by the user.
2. If working inside a repository, inspect obvious project context files.
3. If project context is unavailable, write: `Project context not found; the relevance below is generic.`
4. For each relevant result, identify the result, possible project use, required hypotheses, mismatch or risk, and next check.

Do not postpone project relevance to an optional final section.

## Citation And External Comparison

When using the source, cite page, section, theorem, proposition, lemma, definition, equation, remark, or example numbers whenever available.

When using external sources:

1. Prefer primary or authoritative sources: arXiv, published versions, author pages, official errata, cited original papers, MathSciNet, ZbMATH, and reputable lecture notes.
2. Cite the source and distinguish latest-version checks from mathematical verification.
3. Do not treat blogs, MathOverflow, or informal notes as definitive unless clearly marked as informal evidence.

If internet access is unavailable or not used, write: `External comparison was not performed because internet access was unavailable or not requested.`

## Depth 1: Survey Mode

Use `depth1` for a fast but useful reading pass.

Required output:

```markdown
# Depth1 mathematical reading report

## 0. Scope
- Input:
- Source/version:
- Checked parts:
- External comparison:
- Project context source:
- Limitations:

## Project relevance
| Result or idea | Possible project use | Required hypotheses | Risk / next check |

## 1. Main point
- Central question:
- Main contribution:
- Relation to known results:
- Key mathematical objects:

## 2. Main results
| Label | Source states | Informal meaning | Hypotheses | Status |

## 3. Notation dictionary
| Symbol | Meaning | Type/object | Where defined | Warning |

## 4. Minimal assumption list
| Assumption | Where used or likely used | Risk if absent |

## 5. Quick correctness notes
- Type/domain/codomain issues noticed:
- Hidden assumptions noticed:
- Citations or external facts that need checking:
- Any possible issue:

## 6. Best next question
```

Keep depth1 concise. Do not attempt a full proof audit.

## Depth 2: Standard Audit Mode

Use `depth2` for the default full reading audit.

Required output:

```markdown
# Depth2 mathematical literature audit

## 0. Scope and version status
- Input:
- Title:
- Authors:
- Version/date:
- Publication status, if checked:
- arXiv/latest version status, if checked:
- Errata status, if checked:
- External comparison status:
- Project context source:
- Limitations:

## Project relevance
| Source result / construction | How it may help the project | Required hypotheses | Compatibility with project | Risk | Next verification |

## 1. One-page summary
- Central problem:
- Main theorem(s):
- Main construction(s):
- New idea:
- Relation to prior work:
- Later use or expected applications:

## 2. Result index
| Label | Type | Source states | Hypotheses | Conclusion | Used for | Dependencies | Audit status |

## 3. Notation dictionary
### 3.1 Global notation
| Symbol | Meaning | Type/category | Defined at | Used in | Warning |

### 3.2 Local notation
| Symbol | Local meaning | Section/proof | Scope | Warning |

### 3.3 Overloaded or easily confused notation
| Symbol | Possible meanings | How to distinguish | Risk |

## 4. Assumption ledger
| Assumption | Appears in | Used for | Is it necessary? | Risk if removed |

## 5. Proof dependency map

## 6. Correctness audit
### 6.1 Type and domain/codomain checks
### 6.2 Logical dependency checks
### 6.3 Hidden assumption checks
### 6.4 Formula, sign, grading, twist, and index checks
### 6.5 External reference checks
| Claim using external reference | Cited source | What must the source provide | Checked? | Status |
### 6.6 Possible issues or unresolved points

## 7. External literature comparison
| Source claim | External source | Agreement | Difference in hypotheses or formulation | Confidence |

## 8. Examples and sanity checks
### 8.1 Trivial sanity check
### 8.2 Representative nontrivial example
### 8.3 Boundary case or hypothesis-failure risk

## 9. Reading route
- If the user only wants the results, read:
- If the user wants the proof, read:
- If the user wants to apply this to the project, focus on:
- Most likely technical bottleneck:
- Best next deep-dive question:
```

Depth2 should be thorough but not line-by-line.

## Depth 3: Deep Proof Audit Mode

Use `depth3` when the user requests a proof, a deeper explanation, a correctness audit of a specific result, or a detailed example.

If the user does not specify a target, choose the main theorem or the most project-relevant result and state that choice.

Required output:

```markdown
# Depth3 deep proof audit

## 0. Target and scope
- Target theorem/proposition/lemma/definition/section:
- Exact statement:
- Source location:
- External references needed:
- What is checked in this audit:
- What is not checked:

## Project relevance
| Step/result | Why it matters for the project | What project hypothesis is needed | Risk | Follow-up |

## 1. Restatement with all assumptions
### Explicit assumptions
### Implicit or suspected assumptions
### Objects involved
### Conclusion

## 2. Proof strategy in one paragraph

## 3. Atomic proof expansion

### Step n. Short name
**Claim.**
**Input data.**
**Construction.**
**Reason.**
**Cited result or standard fact.**
**Verification.**
**Possible hidden assumption.**
**Status.**

## 4. Symbol flow and type checking
| Object/functor/map | Starts in | Operation | Lands in | Why well-defined | Status |

## 5. Weight, twist, grading, or sign checks
| Object | Weight/twist/degree before | Operation | Weight/twist/degree after | Check |

## 6. Local model or toy model

## 7. Detailed example
- Setup:
- Objects:
- The theorem predicts:
- Direct verification:
- What this example does not show:

## 8. Gap and risk classification
| Location | Type of gap | Description | Severity | How to verify |

## 9. External theorem audit
| External theorem | Needed form | Source | Does source match? | Status |

## 10. Final proof-audit summary
- What has been checked:
- What depends on external references:
- What remains uncertain:
- Any possible issue:
- What to ask next:
```

Every use of "clear", "obvious", "standard", "straightforward", "immediate", "well-known", "by descent", "by base change", or "by adjunction" in the original proof should either be expanded or listed as an unresolved proof step.

## Mathematical Audit Checklist

When relevant, check:

- definitions before use;
- hypotheses of each theorem;
- well-definedness of constructions;
- domains and codomains of maps;
- scheme versus algebraic space versus stack;
- representability, algebraicity, finite type, separatedness, properness, flatness, smoothness, and base change;
- fppf, etale, and Zariski descent distinctions;
- Kummer sequence assumptions, torsion, invertibility, gerbes, stabilizers, and Brauer classes;
- boundedness, perfectness, adjoints, projection formula, dualizing complexes, kernels, convolution order, identity kernels, inverse kernels, and derived enhancements;
- signs, shifts, weights, twists, grading conventions, index conventions, and Chern-character conventions.

## Output Style

Respond in the user's language unless asked otherwise. For Chinese users, write explanations in Chinese while keeping mathematical notation and standard terms precise.

Use tables for audit structure and prose for mathematical explanations. Do not bury uncertainty. Put uncertainty in the relevant row or paragraph.

End with at most one focused follow-up question.
