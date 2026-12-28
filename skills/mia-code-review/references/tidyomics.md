# What the tidyomics packages do better

For code that uses tidy verbs with Bioconductor data, long tables, or single-cell and host RNA-seq data beside the microbiome. If the authors write base R or mia, do not suggest tidy verbs; the reverse holds too. Checked against tidySummarizedExperiment 1.24.0, tidySingleCellExperiment 1.24.0 and tidybulk 2.4.0 by reading help pages and source.

Check each function with `r_help` and the package name. dplyr verbs (`filter`, `mutate`, `left_join`) are methods, so `r_help("filter", "tidySummarizedExperiment")` shows mostly the general dplyr text about data frames: run the line on a few rows of example data instead, and mark it "ran it".

## Better ways

| ID | By hand | Better | Gain | Leave it when | Read |
|---|---|---|---|---|---|
| T1 | `melt()` or `pivot_longer()` on an assay, then joins with taxonomy and sample data | `mia::meltSE(tse, assay.type = "relabundance", add.row = "Phylum", add.col = "group", check.names = FALSE)` | One call, matched by ID, assay named | Joined by ID and right; `psmelt()` in a phyloseq workflow | [OMA 6.4](https://bioconductor.org/books/release/OMA/pages/wrangling.html#melting) |
| T2 | `colData(tse) <- DataFrame(merge(...))` | `dplyr::left_join(tse, meta, by = "PatientID")` with tidySummarizedExperiment loaded and one row per patient in `meta` | Samples keep their order; `merge()` sorts by the key | `match()` is used, or names are checked | [OMA 6.5](https://bioconductor.org/books/release/OMA/pages/wrangling.html#sec-tidy) |
| T3 | Metadata copied out, edited with dplyr and put back | `mutate(tse, age_group = ifelse(age > 60, "old", "young"))`, or `tse$age_group <- ...` | One copy of the metadata | Put back in the same order. Style only: mention once at most | [OMA 6.5](https://bioconductor.org/books/release/OMA/pages/wrangling.html#sec-tidy) |
| T4 | Counts, taxonomy and metadata filtered one by one | `filter(tse, SampleType == "Soil")`, or `tse[, tse$SampleType %in% "Soil"]` | Tables stay in step; the class is kept | Order is checked | [OMA 8.1](https://bioconductor.org/books/release/OMA/pages/subsetting.html#by-sample) |
| T5 | The same block copied per body site or cohort | `lapply(mia::splitOn(tse, by = "cols", group = "site"), my_fun)` | One place to change a setting | The question is whether sites differ: that needs an interaction term | [OMA 6.1](https://bioconductor.org/books/release/OMA/pages/wrangling.html#sec-splitting) |
| T6 | A test on single cells as if each cell were a sample, or a pseudobulk loop | `scrapper::aggregateAcrossCells.se(sce, factors = list(sample = sce$sample, celltype = sce$celltype), assay.type = "counts")`, then test between samples | The sample is the unit | Own sums of raw counts per sample | [Scrapbook](https://bioconductor.org/books/release/scrapbook/multi-condition-analysis.html#differential-expression) |
| T7 | Genes with the same symbol dropped with `!duplicated()` | `tidybulk::aggregate_duplicates(se, feature = "symbol", aggregation_function = sum)` on counts | No counts are lost; stops if a symbol is NA, and genes with an empty symbol become one gene | `rowsum()` on counts | [tidybulk vignette](https://bioconductor.org/packages/release/bioc/vignettes/tidybulk/inst/doc/introduction.html#aggregate-duplicated-transcripts-optional) |
| T8 | edgeR or DESeq2 code repeated for many comparisons of host genes | `tidybulk::test_differential_abundance(se, ~ 0 + condition + batch, contrasts = c("conditionB - conditionA", "conditionC - conditionA"), method = "edgeR_quasi_likelihood")` | Shorter; results next to the genes | Direct edgeR, limma or DESeq2 code that is right. Not for taxa: OMA 15.2 | [tidybulk vignette](https://bioconductor.org/packages/release/bioc/vignettes/tidybulk/inst/doc/introduction.html#basic-differential-expression) |
| T9 | Overlaps of genes, contigs or peaks with loops over start and end | `plyranges::join_overlap_inner(x, y)` | No off-by-one errors | `findOverlaps()` is used: same engine, but `join_overlap_inner()` ignores strand; `join_overlap_inner_directed()` does not | [plyranges vignette](https://bioconductor.org/packages/release/bioc/vignettes/plyranges/inst/doc/an-introduction.html#joins-or-another-way-at-looking-at-overlaps-between-ranges) |

## When the code already uses tidy verbs: check these

| In the code | What can go wrong | What to do |
|---|---|---|
| `mutate(tse, rel = counts / sum(counts))` | Divides by the total of the whole table, not of each sample | **Changes results.** `transformAssay(method = "relabundance")` |
| `count()`, `summarise()`, `pull()` on a SummarizedExperiment | With only tidySummarizedExperiment loaded, works on taxon by sample rows, so each sample counts many times | `table(tse$group)`, or work on `as.data.frame(colData(tse))` |
| `group_by()`, `summarise()`, `distinct()`, `pivot_wider()` | Returns a tibble: tree, altExp and ordinations are gone | Fine for a table; check `class()` before a mia function |
| `library(tidySummarizedExperiment)` and `library(tidySingleCellExperiment)` together | A TreeSE can be taken as a single-cell object, and filters on taxa may fail | Load only tidySummarizedExperiment |
| `library(mia)` after `library(dplyr)` | mia exports old `left_join()`, `full_join()` and others that hide the dplyr ones | `dplyr::left_join()` |
| `aggregate_cells()` without `assays =` | Sums all assays, also log values. Features may be sorted while the feature table is not | `assays = "counts"`; compare row names with an ID column of `rowData()` (add it before) |
| `join_features()` | The default shape was "long", now "wide"; in the long shape `exclude_zeros = TRUE` changes means | Write `shape =` |
| `aggregate_duplicates()` on proportions | Rounds to whole numbers (`keep_integer = TRUE`) | Use on counts, or `keep_integer = FALSE` |
| `keep_abundant()` on taxa | Limits made for RNA-seq remove most taxa | `mia::addPrevalence()` with `mia::subsetBy()` |

For large tables (many taxa times many samples) a long table takes much memory: stay with the assay, or melt only the chosen taxa.

## Gaps on the tidy side

- Tidy verbs on a TreeSE when both tidy packages are loaded: could be improved.
- Aggregation by a sample or taxon variable that keeps the class: exists in mia (`agglomerateByVariable()`).
- Overlaps of genome ranges and gating of tissue regions: out of scope for mia; plyranges and tidySpatialExperiment do it.
