# Check that the skills still hold for the installed Bioconductor release.
#
#   Rscript scripts/check_references.R [folder with the skills, default: skills]
#
# Reads SKILL.md and references/*.md of every skill. Checks each function call in backticks or in an
# ```r block: the function exists, is not deprecated, and has the arguments named in the call. Checks
# each link: the page opens and has the #anchor. Prints file:line, what, why; ends with 1 if there is any.
# Lines under "Not checked" are for information and do not fail.
#
# Old names are not checked. A name counts as old when it is written in one of these ways:
#   - without brackets: `runNMDS`. Only calls are checked: `addNMDS()`.
#   - in a table column headed "By hand", "In the code" or "Old ...": that is the code of the authors.
#   - in a sentence or table cell that says "(now ...)", "deprecated", "defunct", "gone" or "old `name`".
#     There only the part inside "(now ...)" is checked: `cluster()` (now `addCluster()`).
#   - as text in R code. In the list `renamed` of old_names.md, the names left of "=" are the new ones
#     and are checked.
#
# A name without a package passes when it fits in one of the packages that the skill mentions. An
# argument that a function takes through "..." passes when its help page mentions it, or when a function
# takes it that gets the "..." or that the help page links to.
#
# Two things stand under "Not checked" and not under "To correct": a package that is on CRAN or
# Bioconductor but not installed here (write package::function()), and a function that is not found but
# that the authors' column of the same row has too.

folder <- c(commandArgs(trailingOnly = TRUE), "skills")[1]
old_column <- "^(by hand|in the code|old\\b)"
old_sentence <- "\\(now |\\b(deprecated|defunct|gone)\\b|\\bold \x01"
# Tools of the OmicsBase agent, not R functions
agent_tools <- c("r_help", "search_bioc_books", "start_code_review", "read_review_file", "add_review_comments")
# Functions where "..." takes any name: columns, list elements, labels. The same holds for functions with
# an argument FUN or .f, such as apply(): "..." goes to a function that the call chooses.
any_name <- c("c", "list", "cbind", "rbind", "data.frame", "DataFrame", "SimpleList", "List", "tibble",
  "mutate", "transmute", "summarise", "summarize", "reframe", "transform", "within", "aes", "labs", "vars",
  "ExperimentList", "MultiAssayExperiment", "setNames", "switch", "paste", "paste0", "cat", "expand.grid", "with")

problems <- list(); notes <- list()
add <- function(at, what, why) problems[[length(problems) + 1]] <<- c(at, what, why)
note <- function(at, what, why) notes[[length(notes) + 1]] <<- c(at, what, why)

# ---- Read the files -------------------------------------------------------------------------------

# All matches of a pattern in one text, as a character vector
matches <- function(pattern, x) regmatches(x, gregexpr(pattern, x, perl = TRUE))[[1]]

# The code in backticks and in ```r blocks of one file: a data frame with line,
# code, block (TRUE for ```r) and authors, the code in the authors' columns of the same table row
read_code <- function(lines) {
  out <- list(); fence <- ""; block <- NULL; start <- 0; old <- FALSE
  authors <- ""
  keep <- function(line, code, block) out[[length(out) + 1]] <<- data.frame(line, code, block, authors)
  for (i in seq_along(lines)) {
    x <- lines[i]
    mark <- matches("^\\s*(`{3,}|~{3,})", x)
    if (nzchar(fence)) {
      if (length(mark) && startsWith(trimws(mark), fence) && grepl("^\\s*[`~]+\\s*$", x)) {
        if (!is.null(block)) keep(start, paste(block, collapse = "\n"), TRUE)
        fence <- ""; block <- NULL
      } else if (!is.null(block)) block <- c(block, x)
      next
    }
    if (length(mark)) {
      fence <- trimws(mark); start <- i + 1
      if (grepl("^\\s*[`~]+\\s*\\{?r\\b", x, ignore.case = TRUE)) block <- character()
      next
    }
    # Put a mark in place of each piece of code, so that its text does not disturb the splitting
    span <- "(?<!`)(`+)(?!`)(.+?)(?<!`)\\1(?!`)"
    code <- matches(span, x)
    masked <- x
    regmatches(masked, gregexpr(span, masked, perl = TRUE)) <- list(sprintf("\x01%d\x01", seq_along(code)))
    code <- gsub("\\|", "|", gsub("^`+ ?| ?`+$", "", code), fixed = TRUE)
    cells <- masked; authors <- ""
    if (startsWith(trimws(x), "|")) {
      cells <- trimws(strsplit(gsub("^\\s*\\||\\|\\s*$", "", masked), "(?<!\\\\)\\|", perl = TRUE)[[1]])
      if (i < length(lines) && grepl("^\\s*\\|[-:| ]+$", lines[i + 1])) old <- grepl(old_column, cells, ignore.case = TRUE)
      theirs <- old[seq_along(cells)] %in% TRUE
      authors <- paste(code[as.integer(gsub("\x01", "", matches("\x01\\d+\x01", paste(cells[theirs], collapse = " "))))], collapse = " ")
      cells <- cells[!theirs]
    } else old <- FALSE
    for (s in unlist(strsplit(cells, "(?<=[.;])\\s+", perl = TRUE))) {
      if (grepl(old_sentence, s, ignore.case = TRUE, perl = TRUE)) s <- paste(matches("\\(now [^)]*\\)", s), collapse = " ")
      for (n in as.integer(gsub("\x01", "", matches("\x01\\d+\x01", s)))) keep(i, code[n], FALSE)
    }
  }
  do.call(rbind, out)
}

parse_code <- function(code) tryCatch(parse(text = code, keep.source = FALSE), error = function(e) NULL)

# The calls in an expression: a list of package, name, named arguments
find_calls <- function(e) {
  out <- list()
  keep <- function(package, name, args, internal = FALSE)
    out[[length(out) + 1]] <<- list(package = package, name = name, args = args, internal = internal)
  walk <- function(e) {
    if (is.expression(e) || is.pairlist(e)) for (i in seq_along(e)) { if (!identical(e[[i]], quote(expr = ))) walk(e[[i]]) }
    if (!is.call(e)) return()
    head <- e[[1]]; args <- setdiff(names(e), c("", NA))
    if (is.name(head)) keep("", as.character(head), args)
    else if (is.call(head) && as.character(head[[1]])[1] %in% c("::", ":::"))
      keep(as.character(head[[2]]), as.character(head[[3]]), args, identical(head[[1]], quote(`:::`)))
    else walk(head)
    if (identical(head, quote(`<-`)) && identical(e[[2]], quote(renamed)))
      for (new in setdiff(names(e[[3]]), "")) {
        x <- parse_code(new)
        walk(if (length(x) == 1 && (is.name(x[[1]]) || identical(x[[1]][[1]], quote(`::`)))) as.call(list(x[[1]])) else x)
      }
    for (i in seq_along(e)[-1]) if (!identical(e[[i]], quote(expr = ))) walk(e[[i]])
  }
  walk(e)
  Filter(function(x) grepl("^[[:alpha:].][[:alnum:]._]*$", x$name), out)
}

# ---- Look up a function ---------------------------------------------------------------------------

installed <- unique(list.files(.libPaths()))
base_packages <- c("base", "stats", "utils", "methods", "graphics", "grDevices")
loads <- function(p) p %in% installed && suppressWarnings(suppressPackageStartupMessages(requireNamespace(p, quietly = TRUE)))
exported <- function(p, f) if (p == "base") exists(f, baseenv(), inherits = FALSE) else loads(p) && f %in% getNamespaceExports(p)

# Run once per input and keep the answer
once <- function(fun) {
  seen <- list()
  function(...) {
    key <- paste(..., sep = "\r")
    if (is.null(seen[[key]])) seen[[key]] <<- list(fun(...))
    seen[[key]][[1]]
  }
}

# The topics of the help pages of a package: the name of the page, named by topic
topics <- once(function(p) {
  file <- system.file("help", "aliases.rds", package = p)
  if (nzchar(file)) readRDS(file) else character()
})
# What a package says it exports, read without loading it
declared <- once(function(p) {
  file <- system.file("Meta", "nsInfo.rds", package = p)
  if (nzchar(file)) unlist(readRDS(file)[c("exports", "exportMethods")], use.names = FALSE)
})
has <- function(p, f) p == "base" && exported(p, f) || (f %in% declared(p) || f %in% names(topics(p))) && exported(p, f)

get_function <- function(p, f) {
  x <- tryCatch(if (p == "base") get(f, baseenv()) else getExportedValue(p, f), error = function(e) NULL)
  if (is.function(x)) x
}

# The function and all its S4 and S3 methods
with_methods <- function(p, f, fun) {
  out <- list(fun)
  if (methods::is(fun, "genericFunction")) out <- c(out, methods::findMethods(fun)@.Data)
  home <- if (is.null(environment(fun))) baseenv() else topenv(environment(fun))
  tables <- list(home[[".__S3MethodsTable__."]], .BaseNamespaceEnv[[".__S3MethodsTable__."]], home)
  for (table in Filter(is.environment, tables)) {
    s3 <- ls(table, all.names = TRUE)
    out <- c(out, Filter(is.function, mget(s3[startsWith(s3, paste0(f, "."))], envir = table)))
  }
  # Methods with more arguments than the generic keep them in an inner function, .local
  lapply(out, function(m) {
    first <- if (is.call(body(m)) && length(body(m)) > 1) body(m)[[2]]
    if (is.call(first) && length(first) == 3 && identical(first[[2]], quote(.local)))
      if (is.function(first[[3]])) first[[3]] else eval(first[[3]]) else m
  })
}

help_page <- function(p, f) {
  page <- tryCatch(utils::help((f), package = (p)), error = function(e) NULL)
  if (length(page)) tryCatch(utils:::.getHelpFile(page[1]), error = function(e) NULL)
}
rd_tag <- function(x) c(attr(x, "Rd_tag"), "")[1]
rd_find <- function(x, tag) if (rd_tag(x) == tag) list(x) else if (is.list(x)) unlist(lapply(x, rd_find, tag), recursive = FALSE)
words <- function(x) {
  x <- unlist(x)
  unique(sub("[.]+$", "", unlist(regmatches(x, gregexpr("[[:alpha:].][[:alnum:]._]*", x)))))
}
home_of <- function(p, fun) if (is.null(environment(fun))) p else sub("^namespace:", "", environmentName(topenv(environment(fun))))
formal_names <- function(p, f, fun) unlist(lapply(with_methods(p, f, fun), function(m) names(formals(args(m)))))

# The arguments in the code and on the help page of a function
known_args <- once(function(p, f) {
  fun <- get_function(p, f)
  if (is.null(fun)) return(character())
  pages <- lapply(unique(c(p, home_of(p, fun))), help_page, f)
  labels <- lapply(rd_find(rd_find(pages, "\\arguments"), "\\item"), function(x) if (length(x)) x[[1]])
  unique(c(formal_names(p, f, fun), words(list(labels, rd_find(pages, "\\usage"), rd_find(pages, "\\code")))))
})

# The arguments of the functions that get the "..." of a function, and of those that its help page links to
passed_args <- once(function(p, f) {
  seen <- character(); out <- character()
  has_dots <- function(e) any(vapply(as.list(e)[-1], identical, NA, quote(...)))
  follow <- function(p, f, fun) {
    if (is.null(fun) || paste(p, f) %in% seen || length(seen) > 200) return()
    seen <<- c(seen, paste(p, f))
    out <<- c(out, formal_names(p, f, fun))
    for (m in with_methods(p, f, fun)) {
      walk <- function(e) {
        if (is.call(e)) {
          to <- if (identical(e[[1]], quote(do.call)) && length(e) > 1) e[[2]] else if (has_dots(e)) e[[1]]
          if (is.character(to)) to <- as.name(to[1])
          if (is.name(to) || is.call(to) && as.character(to[[1]])[1] %in% c("::", ":::")) {
            g <- tryCatch(eval(to, environment(m)), error = function(e) NULL)
            if (is.function(g) && !is.primitive(g)) follow(home_of("base", g), as.character(to)[length(to)], g)
          }
        }
        if (is.call(e) || is.pairlist(e)) for (i in seq_along(e)) if (!identical(e[[i]], quote(expr = ))) walk(e[[i]])
      }
      walk(body(m))
    }
  }
  follow(p, f, get_function(p, f))
  for (link in rd_find(help_page(p, f), "\\link")) {
    target <- sub("^.*:", "", sub("\\(\\)$", "", paste(unlist(link), collapse = "")))
    to <- sub(":.*", "", c(attr(link, "Rd_option"), p)[1])
    for (q in unique(c(to, p))) if (q %in% installed && has(q, target)) out <- c(out, known_args(q, target))
  }
  unique(out)
})

# TRUE if calling the function always gives the message that it is deprecated or defunct
is_deprecated <- function(p, f, fun) {
  if (grepl("deprecat|defunct", c(topics(p)[f], "")[1], ignore.case = TRUE)) return(TRUE)
  says <- vapply(with_methods(p, f, fun), function(m) {
    lines <- if (is.call(body(m)) && identical(body(m)[[1]], quote(`{`))) as.list(body(m))[-1] else list(body(m))
    any(vapply(lines, function(l) is.call(l) && grepl("(^|:)(\\.Deprecated|\\.Defunct|deprecate_(soft|warn|stop)\\w*)$",
      paste(deparse(l[[1]]), collapse = "")), NA))
  }, NA)
  says[1] || length(says) > 1 && all(says[-1])
}

state <- once(function(p, f) {
  fun <- get_function(p, f)
  if (is.null(fun)) paste("not a function in", p)
  else if (is_deprecated(p, f, fun)) paste("deprecated or defunct in", p)
  else ""
})

# "" if the call is right in this package, else what is wrong
check_in <- function(p, f, args) {
  if (nzchar(state(p, f)) || !length(args)) return(state(p, f))
  fun <- get_function(p, f)
  formal <- formal_names(p, f, fun)
  open <- "..." %in% formal || is.null(args(fun))
  if (open && (f %in% any_name || any(c("FUN", ".f") %in% formal))) return("")
  # R completes the start of an argument name, but not after "..."
  wrong <- args[!vapply(args, function(a) a %in% known_args(p, f) || !open && any(startsWith(formal, a)), NA)]
  if (length(wrong) && open) wrong <- setdiff(wrong, passed_args(p, f))
  if (length(wrong)) sprintf("no argument %s in %s %s", paste(wrong, collapse = ", "), p, utils::packageVersion(p)) else ""
}

available <- local({
  seen <- NULL
  function(p) {
    if (is.null(seen)) seen <<- tryCatch(rownames(utils::available.packages(repos = suppressMessages(BiocManager::repositories()))), error = function(e) character())
    !length(seen) || p %in% seen
  }
})

check_call <- function(at, call, packages, authors) {
  shown <- paste0(if (nzchar(call$package)) paste0(call$package, "::"), call$name, "()")
  if (nzchar(call$package)) {
    p <- call$package
    if (!p %in% installed) {
      if (available(p)) note(at, shown, paste("package", p, "is not installed here"))
      else add(at, shown, paste("package", p, "is not installed, nor on CRAN or Bioconductor"))
    } else if (!loads(p)) note(at, shown, paste("package", p, "does not load"))
    else if (call$internal) { if (!exists(call$name, asNamespace(p), inherits = FALSE)) add(at, shown, paste("not in", p)) }
    else if (!exported(p, call$name)) add(at, shown, sprintf("not in %s %s", p, utils::packageVersion(p)))
    else if (nzchar(why <- check_in(p, call$name, call$args))) add(at, shown, why)
    return(invisible())
  }
  # First the packages of the skill, then all others
  found <- Filter(function(p) has(p, call$name), packages)
  if (!length(found)) found <- Filter(function(p) has(p, call$name), setdiff(installed, packages))
  if (!length(found)) {
    why <- "not found in any installed package"
    return(if (call$name %in% authors) note(at, shown, why) else add(at, shown, why))
  }
  why <- character()
  for (p in found) { why <- c(why, check_in(p, call$name, call$args)); if (!nzchar(why[length(why)])) return(invisible()) }
  add(at, shown, paste(unique(why), collapse = "; "))
}

# ---- Links ----------------------------------------------------------------------------------------

# Get each page once, at most 4 at a time from one server. A second try for pages without a clear answer.
get_pages <- function(urls) {
  pages <- list()
  for (try in 1:2) {
    left <- urls[!vapply(urls, function(u) isTRUE(pages[[u]]$status %in% c(200, 301, 302, 303, 307, 308, 404, 410)), NA)]
    if (!length(left)) break
    pool <- curl::new_pool(total_con = 12, host_con = 4)
    lapply(left, function(u) {
      # A DOI is right when doi.org knows it; many publishers refuse programs, so do not go on to them
      h <- curl::new_handle(followlocation = !grepl("^https?://(dx\\.)?doi\\.org/", u), timeout = 25, connecttimeout = 10,
        useragent = "omicsbase-skills link check")
      curl::curl_fetch_multi(u, handle = h, pool = pool,
        done = function(r) pages[[u]] <<- list(status = r$status_code, text = rawToChar(r$content[r$content != 0])),
        fail = function(m) pages[[u]] <<- list(status = 0, text = m))
    })
    curl::multi_run(timeout = 40, pool = pool)
  }
  pages
}

check_links <- function(links) {
  links$page <- sub("#.*", "", links$url)
  links$anchor <- ifelse(grepl("#", links$url), utils::URLdecode(sub("^[^#]*#", "", links$url)), "")
  pages <- get_pages(unique(links$page))
  for (i in seq_len(nrow(links))) {
    l <- links[i, ]; page <- pages[[l$page]]
    if (isTRUE(page$status %in% c(404, 410))) add(l$at, l$url, paste("page not found,", page$status))
    else if (is.null(page) || !(page$status %in% 200:399)) note(l$at, l$url, paste("no clear answer:", if (is.null(page)) "too slow" else if (page$status) page$status else page$text))
    else if (nzchar(l$anchor) && !grepl("^L\\d+", l$anchor)) {
      id <- sprintf("(?i)\\s(id|name)\\s*=\\s*[\"']?(user-content-)?(?-i:\\Q%s\\E)[\"'\\s>]", l$anchor)
      if (!grepl(id, page$text, perl = TRUE, useBytes = TRUE)) add(l$at, l$url, paste0("no #", l$anchor, " on the page"))
    }
  }
}

# ---- Run ------------------------------------------------------------------------------------------

clock <- function() proc.time()[["elapsed"]]
start <- clock()
links <- NULL; n_calls <- 0; n_files <- 0
for (skill in list.dirs(folder, recursive = FALSE)) {
  files <- c(file.path(skill, "SKILL.md"), sort(list.files(file.path(skill, "references"), "\\.md$", full.names = TRUE)))
  files <- files[file.exists(files)]
  text <- lapply(setNames(files, files), readLines, warn = FALSE, encoding = "UTF-8")
  packages <- unique(c(intersect(words(text), installed), base_packages))
  code <- lapply(text, read_code)
  own <- unlist(lapply(code, function(x) unlist(lapply(x$code[x$block], function(b) matches("[\\w.]+(?=\\s*(<-|=)\\s*function\\b)", b)))))
  for (f in files) {
    n_files <- n_files + 1
    for (i in seq_len(NROW(code[[f]]))) {
      x <- code[[f]][i, ]
      parsed <- parse_code(x$code)
      if (is.null(parsed)) {
        if (x$block || grepl("^[[:alpha:].][[:alnum:]._:]*\\(", x$code)) note(paste0(f, ":", x$line), substr(sub("\n.*", " ...", x$code), 1, 60), "not complete R code")
        next
      }
      for (call in find_calls(parsed)) {
        if (call$name %in% c(own, agent_tools)) next
        n_calls <- n_calls + 1
        line <- x$line
        if (x$block) line <- line + c(grep(paste0(call$name, "\\b"), strsplit(x$code, "\n")[[1]]), 1)[1] - 1
        check_call(paste0(f, ":", line), call, packages, words(x$authors))
      }
    }
    for (i in seq_along(text[[f]])) {
      url <- sub("[.,;:]+$", "", matches("https?://[^\\s<>()\"'`|\\]]+", text[[f]][i]))
      url <- url[!grepl("OWNER|raw.githubusercontent.com/$|api.github.com/repos/$", url)]
      if (length(url)) links <- rbind(links, data.frame(at = paste0(f, ":", i), url))
      for (to in matches("(?<=\\]\\()(?!https?:|#|mailto:)[^)\\s#<]+", gsub("`[^`]*`", "", text[[f]][i])))
        if (!file.exists(file.path(dirname(f), to))) add(paste0(f, ":", i), to, "no such file")
    }
  }
}
if (!n_files) stop("No SKILL.md found under ", folder)
code_time <- clock() - start
start <- clock()
if (length(links)) check_links(links)

show <- function(x) for (l in unique(x)) cat(sprintf("%s  %s  %s\n", l[1], l[2], l[3]))
cat(sprintf("%s, Bioconductor %s. %d files, %d calls (%.0f s), %d links (%.0f s)\n", R.version.string,
  BiocManager::version(), n_files, n_calls, code_time, NROW(links), clock() - start))
if (length(notes)) { cat("\nNot checked:\n"); show(notes) }
if (length(problems)) { cat("\nTo correct:\n"); show(problems); quit(status = 1) }
cat("\nNothing to correct.\n")
