# Optional rebuild from the private scored export. Keep the input outside this repository.
path <- Sys.getenv("HOUSING_SCORED_CSV")
if (!file.exists(path)) stop("Set HOUSING_SCORED_CSV to the private scored CSV.")
raw <- read.csv(path, stringsAsFactors = FALSE)
students <- subset(raw, student_status == "Yes")
stopifnot(nrow(raw)==144, nrow(students)==136)
fields <- c("overall_satisfaction","location","living_space","affordability",
            "amenities","safety","physical_condition","maintenance")
labels <- c("Overall satisfaction","Location convenience","Living space",
            "Affordability","Amenities","Safety and security","Physical condition",
            "Maintenance response")
counts <- do.call(rbind, lapply(fields, function(f) {
  x <- students[[paste0(f,"_score")]]
  stopifnot(length(x)==136, all(is.na(x) | x %in% 1:5))
  c(tabulate(x, nbins=5), sum(is.na(x)))
}))
colnames(counts) <- c(paste0("score",1:5),"unrated")
out <- data.frame(item=labels,counts,row.names=NULL)
stopifnot(identical(as.integer(counts[1,]),c(3L,13L,26L,75L,18L,1L)))
dir.create("refresh", showWarnings=FALSE)
write.csv(out,"refresh/ratings.csv",row.names=FALSE)
