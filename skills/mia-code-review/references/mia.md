# What mia, miaViz and miaTime do better

For code in base R, phyloseq, vegan or mia. Checked against mia 1.22.1, miaViz 1.22.0, miaTime 1.4.1 and the OMA release of December 2026. The columns "By hand" show what to look for in the authors' code. Before you use a row:

1. `r_help` finds the function, and the arguments are there.
2. The column "Leave it when" does not apply, and the authors do not already use the function (search the scripts, commented code too).
3. You can fill in every argument for this code, and the result is the same as theirs, or you say what changes.
4. `search_bioc_books` (book `oma`) finds the section. OMA extras is a separate book and is not in that search. The addresses here were opened in December 2026.

`subsetBy()`, `addQC()`, `parseTaxonomy()` and `method = "multiplicative_replacement"` are new in mia 1.22. Say so to authors who use an older version.

## Import and containers

| ID | By hand | Better | Gain | Leave it when | Read |
|---|---|---|---|---|---|
| M1 | Reads BIOM, QIIME 2, MetaPhlAn, HUMAnN, mothur files and splits the taxonomy string | `importBIOM()`, `importQIIME2()`, `importMetaPhlAn()`, `importHUMAnN()`, `importMothur()`; a taxonomy column: `parseTaxonomy()` | Ranks matched by prefix, tables linked by name, MetaPhlAn ranks kept apart | The split was checked; qiime2R or phyloseq import works | [OMA 4.1.1](https://bioconductor.org/books/release/OMA/pages/import.html#standard-data-formats) |
| M2 | Counts, taxonomy, metadata kept apart and matched by position | `TreeSummarizedExperiment(assays = SimpleList(counts = counts), colData = meta, rowData = tax)` after ordering by name | All parts are subset together | Names are checked, or phyloseq is used. The container already refuses tables whose names differ: not a gap | [OMA 4.1.2.2](https://bioconductor.org/books/release/OMA/pages/import.html#constructing-treese) |
| M3 | Joins count tables of runs or cohorts, `x[is.na(x)] <- 0` | `mergeSEs(list(tse1, tse2), assay.type = "counts", missing.values = NA)`; 0 only if both studies could find the taxon | Taxonomy and sample data joined too; the fill value is written down | Same features in the same order: `cbind()`; `merge_phyloseq()` | [OMA 6.3](https://bioconductor.org/books/release/OMA/pages/wrangling.html#merging) |
| M4 | Several omics tables joined with `match()` or `intersect()` | `MultiAssayExperiment()` with `intersectColumns()` | Tables stay in step | Two tables, one checked join | [OMA 3.8](https://bioconductor.org/books/release/OMA/pages/containers.html#sec-mae) |

## Filtering, merging, transforming

| ID | By hand | Better | Gain | Leave it when | Read |
|---|---|---|---|---|---|
| M5 | Sums by the name of one rank | `agglomerateByRank(tse, rank = "Genus", empty.rm = FALSE)`; all ranks: `agglomerateByRanks(tse)` | Uses the whole lineage | `tax_glom()`; names are unique | [OMA 9.1](https://bioconductor.org/books/release/OMA/pages/agglomeration.html#by-taxonomy-rank) |
| M6 | Sums samples per subject or taxa per group in a loop | `agglomerateByVariable(tse, by = "cols", group = "subject")` | Sample data and taxonomy stay attached | A mean is wanted (this sums); `rowsum()` on a matrix | [OMA 9.2](https://bioconductor.org/books/release/OMA/pages/agglomeration.html#by-variable) |
| M7 | Drops rare taxa, or renames them "Other" by hand; "core", "occupancy" or "occurrence" limits | `subsetBy(addPrevalence(tse, assay.type = "relabundance", detection = 0.001), rows = prevalence > 0.1, collapse = TRUE)` | Limits are written down; totals stay the same | `rowMeans(x > 0) > 0.1` is right and short. "At least" needs `>=` | [OMA 8.6.1](https://bioconductor.org/books/release/OMA/pages/subsetting.html#sec-agglomerate_prev) |
| M8 | Proportions or clr by formula | `transformAssay(tse, assay.type = "counts", method = "relabundance")`; `transformAssay(tse, assay.type = "counts", method = "clr", pseudocount = 0.5)`; to replace only the zeros: `method = "multiplicative_replacement"`, then clr on that assay | Right direction; the pseudocount is visible | The formula is right | [OMA 10.3](https://bioconductor.org/books/release/OMA/pages/transformation.html#in-practice) |

## Diversity, ordination, groups

| ID | By hand | Better | Gain | Leave it when | Read |
|---|---|---|---|---|---|
| M9 | One rarefied draw, or own loop over many draws | `addAlpha(tse, assay.type = "counts", index = "observed_richness", niter = 100, sample = depth)`; `getDissimilarity(tse, method = "bray", niter = 100, sample = depth)`; `set.seed()` first | Mean over draws, repeatable | `vegan::avgdist()`; own loop with a seed, which before mia 1.21.12 was the safer way for alpha diversity | [OMA 10.5](https://bioconductor.org/books/release/OMA/pages/transformation.html#sec-rarefaction) |
| M10 | Diversity computed apart and joined back | `addAlpha(tse, assay.type = "counts", index = "shannon_diversity")`; Berger-Parker: `index = "dbp_dominance"` | Values stored with the samples | Joined by name; Hill numbers of any order are needed | [OMA 12.2.1](https://bioconductor.org/books/release/OMA/pages/alpha_diversity.html#sec-estimate-diversity) |
| M11 | `vegdist(t(x))`, `cmdscale()`, `ape::pcoa()`, percentages typed in | `addMDS(tse, assay.type = "relabundance", method = "bray")`, plot with `miaViz::plotOrdination(tse, "MDS", colour.by = "group")` | Scores stay with samples; no typed numbers | The code is right and the numbers come from the object | [OMA 13.4.1](https://bioconductor.org/books/release/OMA/pages/community_similarity.html#sec-comparing-communities-by-beta-diversity-analysis) |
| M12 | `adonis2()` with no dispersion test, or terms in sequence | `getPERMANOVA(tse, assay.type = "relabundance", method = "bray", formula = x ~ group + age, na.action = na.exclude)` | Marginal tests and dispersion in one call | `by` is stated and `betadisper()` was run. Repeated samples: `strata` and `permutations` are passed on to `adonis2()`; the permutations must stay within subjects | [OMA 13.3](https://bioconductor.org/books/release/OMA/pages/community_similarity.html#sec-permanova) |
| M13 | `dbrda()` or `capscale()`, tests and plot in pieces | `addRDA(tse, assay.type = "relabundance", formula = x ~ group + age, method = "bray", na.action = na.exclude)`, `miaViz::plotRDA(tse, "RDA")` | Model, tests and scores together | vegan with terms and distance stated; models with `Condition()` | [OMA 13.5.1](https://bioconductor.org/books/release/OMA/pages/community_similarity.html#redundancy-analysis) |
| M14 | Top taxa by summed counts | `getTop(tse, top = 10, method = "mean", assay.type = "relabundance")` | Deep samples do not decide the list | Proportions are used | [OMA 7.1](https://bioconductor.org/books/release/OMA/pages/quality_control.html#sec-qc-summarize) |
| M15 | Every taxon seen in a blank is removed | `addContaminantQC(tse, assay.type = "counts", control = "is_blank", method = "prevalence")` | Score per taxon; real taxa that leak into blanks can stay | decontam is used directly | [OMA 7.2.2](https://bioconductor.org/books/release/OMA/pages/quality_control.html#contaminant-sequences) |
| M16 | Loop of `cor.test()` over two tables | `getCrossAssociation(mae, assay.type1 = "clr", assay.type2 = "log10", method = "spearman", test.signif = TRUE)` | Adjusted p-values over all pairs | Covariates or repeated samples: it takes neither | [OMA 20](https://bioconductor.org/books/release/OMA/pages/cross_correlation.html) |

## Differential abundance

mia has no function of its own for this. Do not write "use mia". Suggest only when the present model is wrong or much longer than needed.

| ID | Need | Option | Read |
|---|---|---|---|
| M17 | Two groups, or covariates | A Wilcoxon test on proportions with adjusted p-values; `Maaslin2(fixed_effects = c("group", "age"))`; `LimROTS(meta.info = , group = , formula.str = )` on log values | [OMA 15.2](https://bioconductor.org/books/release/OMA/pages/differential_abundance.html#sec-daa-recommendations) |
| M18 | Presence/absence | `maaslin3(formula = ~ group + total)` after `addQC(tse)`; Firth regression (`logistf`) when a taxon is missing in one group | [OMA 16.2](https://bioconductor.org/books/release/OMA/pages/differential_prevalence.html#sec-DPA) |
| M19 | Repeated samples | `LimROTS(correlation_block = "subject")`; `maaslin3(fixed_effects = c("group", "time"), random_effects = "subject")` | [OMA extras 6.3](https://microbiome.github.io/OMA-extras/docs/devel/pages/time_series.html#differential-abundance) |

## Time series and figures

| ID | By hand | Better | Gain | Leave it when | Read |
|---|---|---|---|---|---|
| M20 | Loop for the distance to the previous sample of a person | `miaTime::addStepwiseDivergence(tse, time.col = "day", group = "subject", assay.type = "relabundance", method = "bray")` | No pairs across persons; time gaps returned | All pairs within a person are wanted; the loop is right, or it uses UniFrac in phyloseq | [OMA extras 6.2](https://microbiome.github.io/OMA-extras/docs/devel/pages/time_series.html#beta-diversity) |
| M21 | Loop for the distance to the first sample | `miaTime::addBaselineDivergence()`, same arguments; own baseline with `reference =` | The reference sample is stored and can be checked | The baseline is a pool or a donor; the loop is right, or it uses UniFrac in phyloseq | [OMA 13.2](https://bioconductor.org/books/release/OMA/pages/community_similarity.html#sec-divergence) (the idea) |
| M22 | Long chain to a stacked bar plot | `miaViz::plotAbundance(tse, assay.type = "relabundance", group = "Phylum")` | Much shorter | Own design; the ggplot2 code is right | [OMA 11.1](https://bioconductor.org/books/release/OMA/pages/composition.html#sec-composition-barplot) |
| M23 | Box plots with typed p-values | `miaViz::plotBoxplot(tse, col.var = "shannon", x = "group", p.value = res)`, with the p-values of the real model in the data frame `res` | Numbers come from the model | The figure is right | [OMA 12.2.4.1](https://bioconductor.org/books/release/OMA/pages/alpha_diversity.html#visualizing-significance-in-group-wise-comparisons) |
| M24 | Effects shown without intervals, `1.96 * se` in a small study, or intervals by hand from the wrong n | `miaViz::plotForest(res, effect.var = "coef", err.var = "stderr", df = n - p, id.var = "feature")`; a column with degrees of freedom per taxon: `df.var = "df"` | Shows size and uncertainty, t distribution | Large study, or intervals from the method. Standard error bars need only a label; this function draws another figure | [OMA 15.3.3.2](https://bioconductor.org/books/release/OMA/pages/differential_abundance.html#sec-daa-viz) |
| M25 | A forest plot built from a results table: `geom_errorbarh()`, `geom_pointrange()`, `forestploter::forest()`, `forestplot()` with own code for labels, header rows, colours | `miaViz::plotForest(res, effect.var = "est", ci.lower.var = "lwr", ci.upper.var = "upr", pval.var = "q", id.var = "species", order.by = "est", colour.by = "phylum", label.by = "CI")`. Several outcomes grouped under each taxon, with the estimate and p-value as text beside them: `colour.by = "outcome", label.by = c("CI", "P-Value")`; one panel per outcome: `facet.by = "outcome"`. A plain data frame is enough. Own text column: the column name is printed as its heading, so name it as readers should see it, such as `"Estimate (95% CI)"`. The axis title is the name of `effect.var`; change it with `library(patchwork)` and `p[[1]] <- p[[1]] + labs(x = "...")`. With `label.by` the result has several panels, so set title and legend for all of them: `p + plot_layout(widths = c(2, 0.8), guides = "collect") + plot_annotation(title = "...") & theme(legend.position = "bottom")`; on `p[[1]]` alone they can cover the text or be cut. Two text columns run into each other when narrow: first `p[[2]] <- p[[2]] + plot_layout(widths = c(3, 1))`, then `widths = c(2, 1.1)`. The headings of the text columns are drawn below the plot. A caption covers them, and on a high page with few rows they fall off: explain abbreviations with `plot_annotation(subtitle = "...")` instead of `caption`, add `plot.margin = margin(5, 5, 40, 5)` to the last `theme()`, and fit the page height to the rows (about 5 inches for one to three taxa, up to 12 for more). Grouped outcomes come in reverse order in the legend: `p[[1]] <- p[[1]] + guides(colour = guide_legend(reverse = TRUE))` | One call instead of 20 to 100 lines; no typed limits that drop intervals | A layout that it cannot draw is needed (see Known gaps) | [OMA 15.3.3.2](https://bioconductor.org/books/release/OMA/pages/differential_abundance.html#sec-daa-viz) |
| M26 | Values per taxon (estimates, presence, prevalence) drawn around or beside a tree with `ggtree`, `geom_fruit()`, `gheatmap()`, typed positions and labels | Put the values in `rowData(tse)`, matched by name, then `miaViz::plotRowTree(tse, layout = "fan", heatmap.by = c("A", "B"), heatmap.diverging = TRUE, tip.colour.by = "Phylum")`. The column for `tip.colour.by` must be text: use `as.character()`, because miaViz 1.22.0 turns a factor into numbers and the legend loses the names. The tip colours are the package's own: `scale_colour_manual()` after it changes nothing | One colour scale for all rings, a legend, no typed positions. Say which rings or colours of the authors, such as the family, are no longer shown | The authors already use it. It draws tiles, not bars. When their rings have bars, still show it as another way, say that sizes are then read from colours, and list the bars as a gap. If they keep `geom_fruit()`: it scales each ring by itself, so bars of two rings cannot be compared by length; ask whether that is meant. Zero lines typed with `geom_vline()` move with the tree depth, `offset` and the ring width, not with the range of the values; labels typed with `grid.text()` move with the page size | [OMA 5.6](https://bioconductor.org/books/release/OMA/pages/taxonomy.html#visualizing-phylogeny) (the tree; for the rings `?plotRowTree`) |
| M27 | A taxonomic tree built by hand, or in more steps than needed | `tse \|> agglomerateByRank(rank = "Species") \|> addHierarchyTree()` | Short. `addHierarchyTree()` puts a new tree in place of the old one, so pruning or updating the tree before it is not needed, and can stop with an error or drop taxa: say this in the comment | A phylogeny is wanted: `agglomerateByRank(update.tree = TRUE)` and no `addHierarchyTree()` | [OMA 5.4](https://bioconductor.org/books/release/OMA/pages/taxonomy.html#sec-fly-tree) |
| M28 | Results of a model kept in separate files and matched to taxa by name again and again | `rowData(tse)$est <- res$est[match(rownames(tse), res$feature)]` | Taxa, tree and results stay together, and the plots of miaViz can use them | Only a table is needed | search `oma`: "rowData" |

## When the code already uses mia: defaults to check

| Function | Default that surprises |
|---|---|
| `addAlpha`, `getDissimilarity`, `addMDS`, `getPrevalence`, `getTop`, `transformAssay`, miaTime functions, `plotAbundance` | `assay.type = "counts"`. Look for it written out. |
| Importers, `convertFromPhyloseq` | The table is named "counts" even if it holds proportions. |
| `importMetaPhlAn` | The main object holds the lowest rank, which can be strains; species are in `altExp(tse, "species")`. |
| `importHUMAnN` | Totals and per-species rows stay in one table. Choose one before any total or test. |
| `agglomerateByRank` | Without `rank`, the highest rank. Taxa without a name at the rank are dropped (`empty.rm = TRUE`); "uncultured" counts as a name; all assays are summed, also clr. Row names of the result are already readable labels. |
| `getTaxonomyLabels` | When rows end at different ranks, every label gets a prefix (`Genus:Bacteroides`); when one row has no taxonomy at all, it returns the old row names. |
| `getPrevalent` | More than 50% of samples, and strictly more, not "at least". |
| `transformAssay` | No pseudocount is added; a given one is added to every value; works per sample. Z-scores per taxon need `MARGIN = "features"`. `pseudocount = TRUE` adds half of the smallest positive value of that assay, so it differs between tables. |
| `getDissimilarity` with `method = "unifrac"` | Unweighted; with `weighted = TRUE` not normalized. `normalized = TRUE` (new in 1.22) matches phyloseq. |
| `addNMDS`, old `runNMDS` | The 500 most variable taxa (`ntop = 500`); `addMDS` uses all; `scater::runMDS` uses 500. |
| `getPrevalence`, prevalence filters | `detection` is a count unless the assay holds proportions or `as_relative = TRUE`; no warning for a value below 1. |
| `addRDA` | Euclidean distance; `getPERMANOVA` uses Bray-Curtis. |
| `addCluster` | Clusters taxa; for samples `by = "cols"`. |
| `getCrossAssociation` | No p-values (`test.signif = FALSE`); Kendall. |
| `mergeSEs` | Fills with `NA`; samples with the same name stay separate; counts are not added up. |
| miaTime functions | `group = NULL`: samples of different persons are treated as one series. |

Deprecated in 1.22 and still working: `subsetByPrevalent`, `subsetByRare` (now `subsetBy()`), `agglomerateByPrevalence` (now `subsetBy(collapse = TRUE)`), `pseudocount = TRUE`. Do not recommend them; do not call them errors. All old function names with the new ones: `references/old_names.md`.

## Known gaps

Start here for "What mia could not do here", but list only what the code needed. Check the exports first, then the full help page of the nearest function: many methods are a value of `method` or `index`, and an argument passed on to vegan through `...` is available. Only what could be added goes into the report, not what is marked "Covered", "Exists" or "Out of scope". Say what each hit does: `calculateOverlap` is a dissimilarity between samples, not a set overlap.

| Need | Group |
|---|---|
| PERMANOVA between pairs of groups with adjusted p-values | Could be added; it is in the development version (1.23), not in 1.22 |
| An example or a warning for PERMANOVA with repeated samples | Could be added; the test itself is possible (`permutations` and `strata` are passed on) |
| Readable labels when taxa without a name are kept, and a remainder row for them | Could be added; authors write long helpers for it |
| Distance of each sample to the centre of its group | Exists: `vegan::betadisper(d, group)$distances`. To a healthy group: covered, `addDysbiosis()` |
| A message for arguments that no function uses (`abund_values`), a check for an unrooted tree in Faith's diversity | Could be added |
| Rarefaction curves | Exists: `vegan::rarecurve()`, used in OMA 10.5 |
| Prevalence, or another value per draw, averaged over rarefactions | Could be added: `getPrevalence()` has no `niter`, `addAlpha()` and `getDissimilarity()` have. Not a mean table: it is no count table |
| Zeros replaced and the other proportions only rescaled | Covered: `transformAssay(method = "multiplicative_replacement")` |
| Core taxa by prevalence | Covered: `getPrevalent()`, `getPrevalentAbundance()`. Occupancy per site and ranking by share of Bray-Curtis similarity: exists elsewhere |
| Covariates or repeated samples in `getCrossAssociation()` | Could be added; mixed models exist elsewhere |
| Ordinal or Firth regression per taxon | Could be added; OMA shows own code ([15.3.5.2](https://bioconductor.org/books/release/OMA/pages/differential_abundance.html#a-non-parametric-alternative-to-maaslin2)) and `logistf` |
| Venn or UpSet sets with a fair rule for unequal groups | Could be added; UpSetR and others draw them |
| Bars (with sign) in rings around a tree | Could be added to miaViz; `plotRowTree()` draws tiles only. Until then `ggtreeExtra` |
| `plotForest()`: number of decimals in the labels (always two for the estimate, three for the p-value, with "<0.001"), heading for adjusted p-values (always "P-Value"), room for the headings of the text columns (drawn below the plot, lost on a page with few rows), header rows per taxon. Text columns beside grouped estimates are possible (M25): not a gap | Could be added to miaViz |
| `plotRowTree()`: colours by a factor become numbers | Could be corrected in miaViz; until then `as.character()` |
| Circular bar plots and dot plots of a results table | Exists elsewhere, fine as it is: `ggplot2` |
| Differential abundance models, networks (SpiecEasi, NetCoMi), prediction (mikropml), batch correction (MMUPHin), generalized UniFrac (GUniFrac), Procrustes (`vegan::protest`), variable selection for RDA (`vegan::ordiR2step`), gene-length normalization (`scuttle::calculateTPM`) | Exists elsewhere, fine as it is |
| Steps done in R on the table are in scope: sort them above. Survey weights, read quality control, denoising, taxonomic assignment, tree building | Out of scope |

The groups are a proposal from reading help pages, not a decision of the mia developers.
