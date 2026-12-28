# OmicsBase skills

Skills for [OmicsBase](https://omicsbase.utu.fi), for the analysis of omics data in R. A skill is a
set of written instructions that the agent loads for one kind of task. Each skill is a folder with a
`SKILL.md` file in the [Agent Skills](https://agentskills.io) format.

The repository is open to every omics field. It has two skills for the review of analysis code: one for
microbiome research, and one for the other fields, with reference files for RNA-seq and single-cell so far.

## Skills

| Field | Skill | When to use |
|-------|-------|-------------|
| Microbiome | [`mia-code-review`](skills/mia-code-review/SKILL.md) | When you want comments on the analysis code of a microbiome paper or project: where mia, miaViz, miaTime or a tidyomics package does a step better, with the section of [Orchestrating Microbiome Analysis](https://bioconductor.org/books/release/OMA/) to read, and what a person should check |
| RNA-seq, single-cell and other omics | [`bioc-code-review`](skills/bioc-code-review/SKILL.md) | When you want comments on the analysis code of any other omics paper or project: mistakes that change results, where a Bioconductor or other package does a step better, with the book section to read, and what a person should check |

You do not have to name a skill, a field or a package. The agent chooses the skill from its description
and sees the field in the code. A project with microbiome data and other omics gets one review with both
skills, if you have added both. Fields without a reference file, such as spatial omics, proteomics and
metabolomics, are reviewed with the help pages and the Bioconductor books, and the agent says so. The
skills are not for the code of R packages.

## Add a skill to OmicsBase

1. Open **Skills**, click **+** and choose **Install from GitHub**.
2. Enter `0xMuluh/omicsbase-skills` and click **Install**.
3. Choose a skill from the list and click **Install** again. For the other skill, repeat the steps.

The skill is then in your own account. In a note, ask for example:
`Please do a code review of https://github.com/OWNER/REPOSITORY`.

## Use a skill in another agent

```bash
npx skills add 0xMuluh/omicsbase-skills -g
```

The skills are written for the tools of OmicsBase. They look up R help pages, search the Bioconductor
books, and save their comments in the review panel of the note. Without the panel they write the review as
text; without the other two, the agent has to look things up in R and in the online books.

## Read the comments before you use them

A review by a skill is a first pass. Its comments can be wrong or incomplete, so check them before you
change code or send them to anyone.

## Related skills

- [package-development-skills](https://github.com/0xMuluh/package-development-skills): developing and maintaining R packages
- [Bioconductor/ai-agent-skills](https://github.com/Bioconductor/ai-agent-skills): preparing and reviewing Bioconductor packages

## License

MIT, see [LICENSE](LICENSE).
