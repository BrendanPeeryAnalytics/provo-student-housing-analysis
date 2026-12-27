# Run from the repository root. No private data or add-on packages required.
ratings <- read.csv("data/ratings.csv",stringsAsFactors=FALSE)
stopifnot(nrow(ratings)==8, !anyDuplicated(ratings$item),
          all(rowSums(ratings[-1])==136), all(ratings[-1]>=0))
ratings$valid <- 136 - ratings$unrated
ratings$positive <- ratings$score4 + ratings$score5
ratings$pct <- 100 * ratings$positive / ratings$valid
overall <- ratings[1,]
stopifnot(overall$item=="Overall satisfaction",overall$valid==135,overall$positive==93)
features <- ratings[-1,]
features <- features[order(features$pct),]
print(ratings[c("item","positive","valid","pct")],row.names=FALSE,digits=4)

# The bar scale starts at zero. Each row uses its own valid response count.
draw_chart <- function(d) {
  par(mar=rep(0,4),family="sans",xaxs="i",yaxs="i")
  plot.new()
  plot.window(xlim=c(0,160),ylim=c(0,10))
  ink <- "#122F49"
  teal <- "#007970"
  label <- function(x,y,s,size=1,col=ink,font=1,adj=0)
    text(x,y,s,adj=c(adj,.5),cex=size,col=col,font=font)
  label(4,9.35,"How students rated seven housing features",1.65,font=2)
  label(4,8.67,"Share selecting one of the two most favorable ratings",1,"#496175")
  label(155,8.67,"Positive / rated",.9,adj=1)
  y <- seq_len(nrow(d))+.75
  rect(43,y-.17,123,y+.17,col="#E7EFF3",border=NA)
  rect(43,y-.17,43+.8*d$pct,y+.17,col=teal,border=NA)
  label(4,y,d$item,1)
  label(135,y,sprintf("%.1f%%",d$pct),1,font=2,adj=1)
  label(155,y,sprintf("%d / %d",d$positive,d$valid),.95,adj=1)
  label(4,.55,"Provo student housing survey   /   136 students   /   Missing and nonrating answers excluded by item",.87,"#496175")
}
if (requireNamespace("ragg",quietly=TRUE)) {
  ragg::agg_png("figures/housing.png",width=1800,height=930,res=150)
} else {
  png("figures/housing.png",width=1800,height=930,res=150)
}
draw_chart(features)
invisible(dev.off())
