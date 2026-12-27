# Demonstrate the original two random stages on invented building counts.
# These rows do not identify actual complexes or reproduce field visits.
draw_sample <- function(buildings) {
  stopifnot(length(buildings)>=20, all(is.finite(buildings)),
            all(buildings>=1), all(buildings==floor(buildings)))
  set.seed(234)
  selected <- sample.int(length(buildings),20,replace=FALSE)
  set.seed(235)
  do.call(rbind,lapply(selected,function(i) {
    n <- buildings[i]
    chosen <- if (n<=2) seq_len(n) else sort(sample.int(n,2,replace=FALSE))
    data.frame(example_complex=i,example_building=chosen)
  }))
}
example <- draw_sample(rep(1:6,each=5))
stopifnot(length(unique(example$example_complex))==20,all(table(example$example_complex)<=2))
print(example)
