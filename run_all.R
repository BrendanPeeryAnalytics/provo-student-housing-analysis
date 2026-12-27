# Run from the checkout root with Rscript --vanilla run_all.R
options(warn=1)
if (is.na(getOption("repos")["CRAN"]) || !nzchar(getOption("repos")["CRAN"]) || getOption("repos")["CRAN"] == "@CRAN@")
  options(repos=c(CRAN="https://cloud.r-project.org"))
inputs <- c("reports/report.qmd", "scripts/analysis.R", "data/ratings.csv", "scripts/sampling.R", "scripts/example_inputs.R", "scripts/prepare.R", "reports/full-study.qmd")
stopifnot(all(file.exists(c(inputs, "renv.lock"))))
quarto <- Sys.which("quarto")
if (!nzchar(quarto)) {
  bundled <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto"
  if (!file.exists(bundled)) stop("Install Quarto and add it to PATH.")
  quarto <- bundled
}

# Reuse exact versions when present. Keep restores out of the user's main library.
lib <- file.path(tools::R_user_dir("peeryanalytics","cache"), R.version$platform,
                 as.character(getRversion()), unname(tools::md5sum("renv.lock")))
dir.create(lib, recursive=TRUE, showWarnings=FALSE)
.libPaths(c(lib, .libPaths()))
if (!requireNamespace("renv", quietly=TRUE)) install.packages("renv", lib=lib)
lock <- renv::lockfile_read("renv.lock")
if (as.character(getRversion()) != lock$R$Version)
  warning("The reference R version is ", lock$R$Version)
expected <- vapply(lock$Packages, function(p) p$Version, character(1))
mismatches <- function() {
  ip <- installed.packages(noCache=TRUE)
  got <- ip[match(names(expected),ip[,"Package"]),"Version"]
  names(expected)[is.na(got) | got != expected]
}
if (length(mismatches())) {
  renv::restore(project=getwd(), library=lib, lockfile="renv.lock", repos=getOption("repos"), prompt=FALSE)
  bad <- mismatches()
  if (length(bad)) stop("Package version mismatch: ",paste(bad,collapse=", "))
}
Sys.setenv(R_LIBS=paste(.libPaths(),collapse=.Platform$path.sep))
Sys.unsetenv(c("HOUSING_PRIVATE_DIR","MLB_ORIGINAL"))
# A new directory prevents stale charts or reports from passing the checks.
out <- tempfile("run-",tmpdir=getwd())
stopifnot(dir.create(out))
for (d in unique(dirname(inputs))) dir.create(file.path(out,d), recursive=TRUE, showWarnings=FALSE)
stopifnot(all(file.copy(inputs,file.path(out,inputs))))
stopifnot(dir.create(file.path(out,"figures")))
setwd(out)
source("scripts/analysis.R")
stopifnot(overall$positive == 93, overall$valid == 135, round(overall$pct, 1) == 68.9)
source("scripts/sampling.R")
for (doc in grep("[.]qmd$",inputs,value=TRUE)) {
  status <- system2(quarto,c("render",doc,"--to","html"))
  html <- sub("[.]qmd$",".html",doc)
  stopifnot(status == 0, file.exists(html), file.size(html)>0,
            !any(grepl('class="cell-output-error',readLines(html,warn=FALSE),fixed=TRUE)))
}
Sys.setenv(HOUSING_SCORED_CSV="demo/results/housing_prepared_all_144.csv")
before <- read.csv("data/ratings.csv")
source("scripts/prepare.R", local=new.env())
stopifnot(identical(before,read.csv("refresh/ratings.csv")), identical(before,read.csv("data/ratings.csv")))
plots <- c("figures/housing.png")
stopifnot(all(file.exists(plots)), all(file.size(plots)>0))
writeLines(capture.output(sessionInfo()),"session-info.txt")
cat("Published results verified. Reports and figures are in ",getwd(),"\n",sep="")
