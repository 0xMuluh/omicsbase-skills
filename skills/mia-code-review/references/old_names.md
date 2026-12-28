# Old function names

Needs `text`, which the second cell of SKILL.md makes.

For the line "Names to update" of the report. Run it only when the code uses mia or miaViz.

```r
# Old function names in mia and miaViz, with the name to use now
renamed <- c(
  addAlpha = "estimateDiversity estimateRichness estimateEvenness estimateDominance estimateFaith",
  addDivergence = "estimateDivergence",
  transformAssay = "transformCounts transformSamples relAbundanceCounts", "transformAssay(MARGIN = 'rows')" = "transformFeatures", "transformAssay(method = 'standardize', MARGIN = 'rows')" = "ZTransform Ztransform",
  rarefyAssay = "subsampleCounts",
  subsetBy = "subsetByPrevalent subsetByPrevalentTaxa subsetByPrevalentFeatures subsetByRare subsetByRareTaxa subsetByRareFeatures",
  "subsetBy(collapse = TRUE)" = "agglomerateByPrevalence mergeFeaturesByPrevalence",
  agglomerateByRank = "mergeFeaturesByRank",
  "agglomerateByRanks(as.list = TRUE)" = "splitByRanks",
  "agglomerateByVariable(by = 'rows')" = "mergeRows mergeFeatures",
  "agglomerateByVariable(by = 'cols')" = "mergeCols mergeSamples",
  agglomerateBySet = "agglomerateByModule",
  getPrevalent = "getPrevalentTaxa getPrevalentFeatures",
  getRare = "getRareTaxa getRareFeatures",
  getTop = "getTopTaxa getTopFeatures",
  getUnique = "getUniqueTaxa getUniqueFeatures",
  getDominant = "perSampleDominantTaxa perSampleDominantFeatures",
  addDominant = "addPerSampleDominantTaxa addPerSampleDominantFeatures",
  summarizeDominance = "countDominantTaxa countDominantFeatures",
  "getDissimilarity(method = 'unifrac')" = "calculateUnifrac calculateUniFrac runUnifrac",
  "getDissimilarity(method = 'jsd')" = "calculateJSD runJSD",
  "getDissimilarity(method = 'overlap')" = "calculateOverlap",
  "addDissimilarity(method = 'overlap')" = "runOverlap",
  addNMDS = "runNMDS", getNMDS = "calculateNMDS", addRDA = "runRDA", getRDA = "calculateRDA",
  addCCA = "runCCA", getCCA = "calculateCCA", addDPCoA = "runDPCoA", getDPCoA = "calculateDPCoA",
  addCluster = "calculateDMN runDMN getDMN bestDMNFit getBestDMNFit",
  getCrossAssociation = "getExperimentCrossAssociation getExperimentCrossCorrelation", "getCrossAssociation(test.signif = TRUE)" = "testExperimentCrossAssociation testExperimentCrossCorrelation",
  convertFromPhyloseq = "makeTreeSEFromPhyloseq makeTreeSummarizedExperimentFromPhyloseq",
  convertToPhyloseq = "makePhyloseqFromTreeSE makePhyloseqFromTreeSummarizedExperiment",
  convertFromBIOM = "makeTreeSEFromBiom makeTreeSummarizedExperimentFromBiom",
  convertFromDADA2 = "makeTreeSEFromDADA2 makeTreeSummarizedExperimentFromDADA2",
  importBIOM = "loadFromBiom", importQIIME2 = "loadFromQIIME2", importQZA = "readQZA",
  importMothur = "loadFromMothur", importMetaPhlAn = "loadFromMetaphlan", importHUMAnN = "loadFromHumann",
  addHierarchyTree = "addTaxonomyTree", getHierarchyTree = "taxonomyTree",
  meltSE = "meltAssay", "x[i, j]" = "subsetSamples subsetFeatures subsetTaxa", "assay(x, 'relabundance')" = "relabundance",
  "miaViz::getHeatmapOrder(method = 'PCA_angle')" = "getNeatOrder",
  "miaViz::plotRowPrevalence" = "plotTaxaPrevalence plotFeaturePrevalence"
)
for (new in names(renamed)) for (old in strsplit(renamed[[new]], " ")[[1]]) {
  hit <- unlist(lapply(names(text), function(f) {
    n <- grep(paste0("\\b", old, "\\("), text[[f]], perl = TRUE)
    n <- n[!grepl("^\\s*#", text[[f]][n])]
    if (length(n)) sprintf("%s:%d", f, n[1])
  }))
  if (length(hit)) cat(old, "->", new, "  first use:", hit, "\n")
}
```

- The list was read in the source of mia 1.22.1 and miaViz 1.22.0. The old names still work there, most with a warning, but `makePhyloseqFromTreeSE` stops with an error; `calculateUniFrac`, `Ztransform` with a small t, `plotTaxaPrevalence` and `plotFeaturePrevalence` are gone.
- Leave out a hit that belongs to another package or that the authors defined themselves.
- Not in the list, because other packages use the same names: `cluster()` (now `addCluster()`) and `full_join()`, `left_join()`, `inner_join()`, `right_join()` on whole objects (now `mergeSEs(join = )`). Name them only when the first argument is a TreeSummarizedExperiment.
- Print `r_help` for a new name that you did not suggest elsewhere only if calls are left; otherwise the list is enough. A new name can have other defaults (`transformAssay()` needs `method`; `getDissimilarity()` takes a matrix with samples in rows, `runUnifrac` one with taxa in rows; `subsetBy()` takes a condition and ignores `detection` and `prevalence` without a message, and its row `Other` keeps the taxonomy of one taxon).

