# OmicsBase skills

Skills for [OmicsBase](https://omicsbase.utu.fi), for the analysis of omics data in R. A skill is a
set of written instructions that the agent loads for one kind of task. Each skill is a folder with a
`SKILL.md` file in the [Agent Skills](https://agentskills.io) format.

The repository is open to every omics field. It starts with one skill for microbiome research.

## Skills

| Field | Skill | When to use |
|-------|-------|-------------|
| Microbiome | [`mia-code-review`](skills/mia-code-review/SKILL.md) | When you want comments on the analysis code of a microbiome paper or project: where mia, miaViz, miaTime or a tidyomics package does a step better, with the section of [Orchestrating Microbiome Analysis](https://bioconductor.org/books/release/OMA/) to read, and what a person should check |

## Add a skill to OmicsBase

1. Open **Skills**, click **+** and choose **Install from GitHub**.
2. Enter `0xMuluh/omicsbase-skills` and click **Install**.

The skill is then in your own account. In a note, ask for example:
`Please do a code review of https://github.com/OWNER/REPOSITORY`.

## Use a skill in another agent

```bash
npx skills add 0xMuluh/omicsbase-skills -g
```

The skills are written for the tools of OmicsBase. `mia-code-review` looks up R help pages and searches
the OMA book, and saves its comments in the review panel of the note. Without the panel it writes the
review as text; without the other two, the agent has to look things up in R and in the online book.

## Read the comments before you use them

A review by a skill is a first pass. Its comments can be wrong or incomplete, so check them before you
change code or send them to anyone.

## Related skills

- [package-development-skills](https://github.com/0xMuluh/package-development-skills): developing and maintaining R packages
- [Bioconductor/ai-agent-skills](https://github.com/Bioconductor/ai-agent-skills): preparing and reviewing Bioconductor packages

## License

MIT, see [LICENSE](LICENSE).
